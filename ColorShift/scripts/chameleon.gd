
extends CharacterBody2D

signal boss_defeated
signal health_changed(new_health: int)


# Horizontal projectile wall settings.
@export var horizontal_wall_count: int = 6
@export var horizontal_wall_speed: float = 350.0
@export var horizontal_wall_interval: float = 0.8
@export var horizontal_wall_projectile_spacing: float = 32.0

@export var horizontal_wall_gap_height: float = 127.0

@export var horizontal_wall_rows: int = 6
@export var horizontal_wall_columns: int = 5

# Platform heights measured upwards from the ground.
@export var horizontal_wall_odd_column_height: float = 190.0
@export var horizontal_wall_even_column_height: float = 127.0

# Set to 0 to use the bottom of the viewport as the ground.
@export var horizontal_wall_ground_screen_y: float = 0.0


@export var projectile_scene: PackedScene
@export var heatseeker_scene: PackedScene
@export var platforms_spell_scene: PackedScene

@export var health: int = 6
@export var rage_per_hit: float = 0.15 # Cuánto acelera por cada golpe recibido

var max_health: int

# Physics and recovery settings.
@export var gravity: float = 980.0
@export var fall_delay: float = 0.15
@export var jump_recovery_duration: float = 0.6
@export var fall_detection_start_delay: float = 0.3

var can_detect_falls: bool = false

# Projectile attack settings.
@export var projectile_count: int = 16
@export var projectile_speed: float = 350.0
@export var projectile_line_interval: float = 0.7

@export var projectile_colors: Array[String] = [
	"RED",
	"BLUE",
	"YELLOW"
]

# Heatseeker settings.
@export var heatseeker_speed: float = 150.0
@export var heatseeker_damage: int = 1

@export var heatseeker_colors: Array[String] = [
	"GREY",
	"RED",
	"BLUE",
	"YELLOW",
	"ORANGE",
	"PURPLE",
	"GREEN"
]

@onready var sprite: AnimatedSprite2D = $Chameleon
@onready var attack_point: Marker2D = $AttackPoint

var _next_color := ""
var _warning := ShaderMaterial.new() # Tiñe lo blanco del jefe con el próximo color

var is_alive: bool = true
var is_running_sequence: bool = false

# Recovery control.
var starting_position: Vector2
var is_recovering: bool = false
var is_falling: bool = false
var is_returning: bool = false
var is_defeated: bool = false

# Every interruption changes this token.
var action_token: int = 0


# --------------------------------------------------
# BOSS ATTACK SEQUENCE
# --------------------------------------------------


var boss_sequence: Array[Dictionary] = [
	{"action": "cast", "spell": "projectile"},
	{"action": "wait", "duration": 1.0},

	{"action": "cast", "spell": "heatseeker"},
	{"action": "wait", "duration": 1.5},

	{"action": "cast", "spell": "platforms_spell"},
	{"action": "wait", "duration": 2.0},

	{"action": "cast", "spell": "horizontal_wall"},
	{"action": "wait", "duration": 2.0}
]


func _ready() -> void:
	max_health = health
	_warning.shader = preload("res://shader/replace_color.gdshader")
	_warning.set_shader_parameter("tolerance", 0.45)
	_warning.set_shader_parameter("flash", 0.5)
	starting_position = global_position
	sprite.play("idle")

	health_changed.emit(health)

	# Give the boss time to settle onto its platform.
	await get_tree().create_timer(fall_detection_start_delay).timeout

	can_detect_falls = true


func _process(_delta: float) -> void:
	var warn := _next_color != "" and sprite.animation == &"cast"
	sprite.material = _warning if warn else null


func _exit_tree() -> void:
	# The level is reloading (player died) or closing: stop the pending attack
	# loops, which would otherwise call get_tree() on a node outside the tree.
	is_alive = false
	action_token += 1


# --------------------------------------------------
# PHYSICS AND FALL DETECTION
# --------------------------------------------------

func _physics_process(delta: float) -> void:
	if is_returning:
		return

	if not is_alive and not is_defeated:
		return

	velocity.x = 0.0

	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()

	# Detect when the Chameleon loses the floor.
	if can_detect_falls and not is_on_floor() and velocity.y > 0.0:
		if not is_recovering:
			_start_fall()


# --------------------------------------------------
# FALL AND RECOVERY
# --------------------------------------------------

func _start_fall() -> void:
	if is_recovering or (not is_alive and not is_defeated):
		return

	is_recovering = true
	is_falling = true

	action_token += 1
	velocity.x = 0.0

	# Falling deals exactly 1 damage.
	if is_alive:
		take_damage(1)

	# Wait until the Chameleon actually lands.
	_wait_for_landing()

func _wait_for_landing() -> void:
	while not is_on_floor():
		if not is_inside_tree():
			return
		await get_tree().physics_frame

	if not is_inside_tree():
		return

	if is_defeated:
		_recover_from_fall()
	elif is_alive:
		_recover_from_fall()

func _recover_from_fall() -> void:
	await get_tree().create_timer(fall_delay).timeout

	# Play hit animation after landing.
	sprite.play("hit")
	await _wait_for_animation("hit")

	if not is_inside_tree():
		return

	# Return to the original position.
	is_returning = true
	is_falling = false
	velocity = Vector2.ZERO

	sprite.play("jump_left")

	var tween := create_tween()

	tween.tween_property(
		self,
		"global_position",
		starting_position,
		jump_recovery_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	if not is_inside_tree():
		return

	global_position = starting_position

	is_returning = false
	is_recovering = false
	is_falling = false
	velocity = Vector2.ZERO

	if is_defeated:
		await _play_death_animation()
		return

	sprite.play("idle")


# --------------------------------------------------
# ANIMATION CONTROL
# --------------------------------------------------

func _wait_for_animation(animation: StringName) -> void:
	var current_token: int = action_token

	while is_alive and current_token == action_token:
		if sprite.animation != animation:
			return

		if not sprite.is_playing():
			return

		await get_tree().process_frame


# --------------------------------------------------
# SPELL PARENT
# --------------------------------------------------

func _spell_parent() -> Node:
	var current_scene: Node = get_tree().current_scene
	return current_scene if current_scene != null else get_tree().root


# --------------------------------------------------
# BOSS FIGHT
# --------------------------------------------------

func start_boss_fight() -> void:
	if is_running_sequence or not is_alive:
		return

	is_running_sequence = true
	_run_boss_sequence()


func _run_boss_sequence() -> void:
	while is_alive:
		for instruction in boss_sequence:
			if not is_alive:
				return

			# Wait until recovery is completely finished.
			while is_recovering and is_alive:
				await get_tree().process_frame

			if not is_alive:
				return

			var action: String = instruction.get("action", "")

			match action:
				"wait":
					var duration: float = instruction.get("duration", 1.0)
					await get_tree().create_timer(duration / _rage()).timeout

				"cast":
					var spell_name: String = instruction.get("spell", "")
					await cast_spell(spell_name)

			# If an attack was interrupted, wait for recovery.
			while is_recovering and is_alive:
				await get_tree().process_frame

			if not is_alive:
				return


# --------------------------------------------------
# SPELLS
# --------------------------------------------------


func cast_spell(spell_name: String) -> void:
	if not is_inside_tree() or not is_alive or is_recovering:
		return

	var current_token: int = action_token

	_next_color = GameManager.pick_random_color() if spell_name == "platforms_spell" else ""
	_warning.set_shader_parameter("new_color", ScreenTransition.COLOR_TINTS.get(_next_color, Color.WHITE))

	# Play cast animation.
	sprite.play("cast")

	# Wait for cast animation to finish or be interrupted.
	while is_inside_tree() and is_alive and current_token == action_token:
		if sprite.animation != &"cast":
			return

		if not sprite.is_playing():
			break

		var tree := get_tree()
		if tree == null:
			return

		await tree.process_frame

	# Check whether the boss still exists.
	if not is_inside_tree() or not is_alive:
		return

	# Cancel if the attack was interrupted.
	if current_token != action_token:
		return

	if is_recovering:
		return

	# Return to idle after casting.
	sprite.play("idle")

	# Execute the spell.
	await spawn_spell(spell_name, current_token)


func spawn_spell(spell_name: String, token: int) -> void:
	if not is_alive or token != action_token:
		return

	match spell_name:
		"projectile":
			await spawn_projectile_attack(token)

		"heatseeker":
			spawn_heatseeker()

		"platforms_spell":
			spawn_platforms_spell()

		"horizontal_wall":
			await spawn_horizontal_wall_attack(token)
		_:
			push_warning("Unknown Chameleon spell: " + spell_name)


# --------------------------------------------------
# PLATFORMS SPELL
# --------------------------------------------------

func spawn_platforms_spell() -> void:
	if platforms_spell_scene == null:
		GameManager.randomize_color(_next_color)
		return

	var spell := platforms_spell_scene.instantiate() as Node2D

	if spell == null:
		push_error("Chameleon: Platforms spell root must be Node2D!")
		GameManager.randomize_color(_next_color)
		return

	spell.set("next_color", _next_color)
	_spell_parent().add_child(spell)
	spell.global_position = attack_point.global_position


# --------------------------------------------------
# HEATSEEKER ATTACK
# --------------------------------------------------

func spawn_heatseeker() -> void:
	if heatseeker_scene == null:
		push_error("Chameleon: heatseeker_scene is not assigned!")
		return

	if heatseeker_colors.is_empty():
		push_warning("Chameleon: No Heatseeker colors configured!")
		return

	var available_colors: Array[String] = []

	var current_color: String = GameManager.get_color_name().to_upper()

	for color in heatseeker_colors:
		if color.to_upper() != current_color:
			available_colors.append(color.to_upper())

	if available_colors.is_empty():
		available_colors = heatseeker_colors.duplicate()

	var selected_color: String = available_colors[
		randi_range(0, available_colors.size() - 1)
	].to_upper()

	var heatseeker := heatseeker_scene.instantiate() as Area2D

	if heatseeker == null:
		push_error("Chameleon: Heatseeker scene root must be Area2D!")
		return

	if not heatseeker.has_method("setup"):
		push_error("Chameleon: Heatseeker scene is missing setup()!")
		heatseeker.free()
		return

	heatseeker.call(
		"setup",
		selected_color,
		heatseeker_speed * _rage(),
		heatseeker_damage
	)

	_spell_parent().add_child(heatseeker)
	heatseeker.global_position = attack_point.global_position


# --------------------------------------------------
# PROJECTILE ATTACK
# --------------------------------------------------

func spawn_projectile_attack(token: int) -> void:
	if projectile_scene == null:
		push_error("Chameleon: projectile_scene is not assigned!")
		return

	if projectile_colors.is_empty():
		push_warning("Chameleon: No projectile colours configured!")
		return

	var viewport_size: Vector2 = get_viewport().get_visible_rect().size

	var screen_to_world: Transform2D = (
		get_viewport().get_canvas_transform().affine_inverse()
	)

	var top_world: Vector2 = screen_to_world * Vector2.ZERO

	var bottom_world: Vector2 = screen_to_world * Vector2(
		0.0,
		viewport_size.y
	)

	for color in projectile_colors:
		if not is_alive or token != action_token:
			return

		spawn_projectile_line(
			color,
			viewport_size,
			screen_to_world,
			token
		)

		await get_tree().create_timer(
			projectile_line_interval / _rage()
		).timeout

		if not is_alive or token != action_token:
			return

	var vertical_distance: float = absf(
		bottom_world.y - top_world.y
	)

	var travel_time: float = vertical_distance / maxf(
		projectile_speed * _rage(),
		1.0
	)

	await get_tree().create_timer(travel_time + 0.2).timeout


func spawn_projectile_line(
	color: String,
	viewport_size: Vector2,
	screen_to_world: Transform2D,
	token: int
) -> void:

	for i in range(projectile_count):
		if not is_alive or token != action_token:
			return

		var projectile := projectile_scene.instantiate() as Area2D

		if projectile == null:
			push_error("Chameleon: Projectile root must be Area2D!")
			return

		projectile.call("setup", color, projectile_speed * _rage())

		_spell_parent().add_child(projectile)

		var screen_x: float = (
			(float(i) + 0.5) / float(projectile_count)
		) * viewport_size.x

		var spawn_screen_position: Vector2 = Vector2(
			screen_x,
			-30.0
		)

		projectile.global_position = (
			screen_to_world * spawn_screen_position
		)



# --------------------------------------------------
# HORIZONTAL PROJECTILE WALL ATTACK
# --------------------------------------------------

func spawn_horizontal_wall_attack(token: int) -> void:
	if projectile_scene == null:
		push_error("Chameleon: projectile_scene is not assigned!")
		return

	if projectile_colors.is_empty():
		push_warning("Chameleon: No projectile colours configured!")
		return

	var viewport_size: Vector2 = get_viewport().get_visible_rect().size

	var screen_to_world: Transform2D = (
		get_viewport().get_canvas_transform().affine_inverse()
	)

	var ground_y: float = horizontal_wall_ground_screen_y

	# Automatically use the bottom of the viewport as the ground.
	if ground_y <= 0.0:
		ground_y = viewport_size.y

	var current_direction: float = 1.0

	for wall_index in range(horizontal_wall_count):
		if not is_inside_tree() or not is_alive or token != action_token:
			return

		# Choose a random platform column and row.
		var selected_column: int = randi_range(
			0,
			horizontal_wall_columns - 1
		)

		var selected_row: int = randi_range(
			0,
			horizontal_wall_rows - 1
		)

		# Odd columns start at 190 pixels.
		# Even columns start at 127 pixels.
		var first_height: float

		if selected_column % 2 == 0:
			first_height = horizontal_wall_odd_column_height
		else:
			first_height = horizontal_wall_even_column_height

		var platform_height: float = (
			first_height + selected_row * 127.0
		)

		# Place the opening immediately above the selected platform.
		var platform_screen_y: float = ground_y - platform_height

		var gap_center_y: float = (
			platform_screen_y - horizontal_wall_gap_height * 0.5
		)

		# Pick one random projectile colour for this entire wall.
		var selected_color: String = projectile_colors.pick_random()

		# First wall goes right, second goes left, and so on.
		var direction: float = current_direction

		var spawn_x: float

		if direction > 0.0:
			spawn_x = -40.0
		else:
			spawn_x = viewport_size.x + 40.0

		# Build the vertical wall.
		var screen_y: float = 0.0

		while screen_y <= viewport_size.y:
			if not is_inside_tree() or not is_alive or token != action_token:
				return

			# Leave the 127-pixel safe opening.
			var inside_safe_gap: bool = (
				absf(screen_y - gap_center_y)
				< horizontal_wall_gap_height * 0.5
			)

			if not inside_safe_gap:
				var projectile := projectile_scene.instantiate() as Area2D

				if projectile == null:
					push_error("Chameleon: Projectile root must be Area2D!")
					return

				if not projectile.has_method("setup_horizontal"):
					push_error(
						"Chameleon: Projectile is missing setup_horizontal()!"
					)
					projectile.free()
					return

				projectile.call(
					"setup_horizontal",
					selected_color,
					horizontal_wall_speed * _rage(),
					direction
				)

				_spell_parent().add_child(projectile)

				projectile.global_position = (
					screen_to_world * Vector2(spawn_x, screen_y)
				)

			screen_y += horizontal_wall_projectile_spacing

		# Wait until the entire wall crosses the screen.
		var travel_time: float = (
			(viewport_size.x + 80.0)
			/ maxf(horizontal_wall_speed * _rage(), 1.0)
		)

		await get_tree().create_timer(travel_time).timeout

		if not is_inside_tree() or not is_alive or token != action_token:
			return

		# Alternate direction for the next wall.
		current_direction *= -1.0

		if wall_index < horizontal_wall_count - 1:
			await get_tree().create_timer(
				horizontal_wall_interval / _rage()
			).timeout

	# Attack finished.


# --------------------------------------------------
# DAMAGE AND DEATH
# --------------------------------------------------

func _rage() -> float:
	return 1.0 + rage_per_hit * (max_health - health)


func take_damage(amount: int) -> void:
	if not is_alive:
		return

	health = maxi(health - amount, 0)

	# Update the health bar.
	health_changed.emit(health)

	print("Chameleon health: ", health)

	if health <= 0:
		_defeat_boss()


func _defeat_boss() -> void:
	if is_defeated:
		return

	is_defeated = true
	is_alive = false
	is_running_sequence = false

	action_token += 1

	velocity.x = 0.0

	boss_defeated.emit()

	# If already recovering, let the recovery finish.
	# Otherwise, play the death animation normally.
	if not is_recovering:
		_play_death_animation()


func _play_death_animation() -> void:
	await get_tree().create_timer(0.3).timeout

	sprite.play("death")
	await sprite.animation_finished

	sprite.stop()
	sprite.frame = sprite.sprite_frames.get_frame_count("death") - 1
