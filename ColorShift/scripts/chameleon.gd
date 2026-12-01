
extends CharacterBody2D

signal boss_defeated
signal health_changed(new_health: int)


# --------------------------------------------------
# ATTACK SCRIPTS
# --------------------------------------------------

const DownwardProjectileAttack = preload("res://scripts/chameleon_downward_projectile.gd")
const SideProjectileAttack = preload("res://scripts/chameleon_side_projectile.gd")

var _downward_attack = DownwardProjectileAttack.new()
var _side_attack = SideProjectileAttack.new()


# --------------------------------------------------
# SCENES
# --------------------------------------------------

@export var projectile_scene: PackedScene
@export var heatseeker_scene: PackedScene
@export var platforms_spell_scene: PackedScene


# --------------------------------------------------
# HEALTH AND RAGE
# --------------------------------------------------

@export var health: int = 6
@export var rage_per_hit: float = 0.15

var max_health: int


# --------------------------------------------------
# PHYSICS AND RECOVERY SETTINGS
# --------------------------------------------------

@export var gravity: float = 980.0
@export var fall_delay: float = 0.15
@export var jump_recovery_duration: float = 0.6
@export var fall_detection_start_delay: float = 0.3

var can_detect_falls: bool = false


# --------------------------------------------------
# DOWNWARD PROJECTILE ATTACK SETTINGS
# --------------------------------------------------

@export var projectile_count: int = 16
@export var projectile_speed: float = 350.0
@export var projectile_line_interval: float = 0.7

@export var downward_projectile_spacing: float = 32.0

# Platform safe lanes.
@export var platform_columns: int = 5
@export var platform_width: float = 128.0
@export var platform_side_offset: float = 64.0
@export var platform_column_spacing: float = 64.0

@export var projectile_colors: Array[String] = [
	"RED",
	"BLUE",
	"YELLOW"
]


# --------------------------------------------------
# SIDE PROJECTILE ATTACK SETTINGS
# --------------------------------------------------

@export var horizontal_wall_count: int = 6
@export var horizontal_wall_speed: float = 350.0
@export var horizontal_wall_interval: float = 0.8

@export var horizontal_wall_projectile_spacing: float = 32.0

@export var horizontal_wall_gap_height: float = 127.0

@export var horizontal_wall_rows: int = 3 # filas de plataformas del nivel 8
@export var horizontal_wall_columns: int = 5

@export var horizontal_wall_odd_column_height: float = 190.0
@export var horizontal_wall_even_column_height: float = 127.0

@export var horizontal_wall_ground_screen_y: float = 0.0


# --------------------------------------------------
# HEATSEEKER SETTINGS
# --------------------------------------------------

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


# --------------------------------------------------
# REFERENCES
# --------------------------------------------------

@onready var sprite: AnimatedSprite2D = $Chameleon
@onready var attack_point: Marker2D = $AttackPoint


# --------------------------------------------------
# GENERAL VARIABLES
# --------------------------------------------------

var _next_color := ""

var _warning := ShaderMaterial.new()

# Anticipación del cambio de color (corto) y hechizo de cada ataque (largo)
const ANTICIPATION_SOUND := preload("res://bso_colorshift/bechamel/daviddumaisaudio-magical-spell-cast-190272.mp3")
const SPELL_SOUND := preload("res://bso_colorshift/bechamel/koiroylers-magic-spell-353606.mp3")
var _anticipation_player := AudioStreamPlayer.new()
var _spell_player := AudioStreamPlayer.new()

var is_alive: bool = true
var is_running_sequence: bool = false


# --------------------------------------------------
# RECOVERY CONTROL
# --------------------------------------------------

var starting_position: Vector2

var is_recovering: bool = false
var is_falling: bool = false
var is_returning: bool = false
var is_defeated: bool = false
var _death_started: bool = false


# Every interruption changes this token.
var action_token: int = 0


# --------------------------------------------------
# BOSS ATTACK SEQUENCE
# --------------------------------------------------

var boss_sequence: Array[Dictionary] = [
	{"action": "cast", "spell": "downward_projectile"},
	{"action": "wait", "duration": 1.0},

	{"action": "cast", "spell": "heatseeker"},
	{"action": "wait", "duration": 1.5},

	{"action": "cast", "spell": "platforms_spell"},
	{"action": "wait", "duration": 2.0},

	{"action": "cast", "spell": "side_projectile"},
	{"action": "wait", "duration": 2.0}
]


# --------------------------------------------------
# READY
# --------------------------------------------------

func _ready() -> void:
	max_health = health

	_warning.shader = preload("res://shader/replace_color.gdshader")
	_warning.set_shader_parameter("tolerance", 0.45)
	_warning.set_shader_parameter("flash", 0.5)

	_anticipation_player.stream = ANTICIPATION_SOUND
	_anticipation_player.bus = "SFX"
	add_child(_anticipation_player)
	_spell_player.stream = SPELL_SOUND
	_spell_player.bus = "SFX"
	_spell_player.max_polyphony = 2 # dura más que la pausa entre ataques
	add_child(_spell_player)

	starting_position = global_position

	sprite.play("idle")

	health_changed.emit(health)

	# Give the boss time to settle onto its platform.
	await get_tree().create_timer(fall_detection_start_delay).timeout

	if not is_inside_tree():
		return

	can_detect_falls = true


func _process(_delta: float) -> void:
	var warn := (
		_next_color != ""
		and sprite.animation == &"cast"
	)

	sprite.material = _warning if warn else null


func _exit_tree() -> void:
	# Stop pending attack loops when the level is reloading.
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

	# Interrupt the current attack.
	action_token += 1
	_anticipation_player.stop()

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

	if not is_inside_tree():
		return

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
					var duration: float = instruction.get(
						"duration",
						1.0
					)

					await get_tree().create_timer(
						duration / _rage()
					).timeout

				"cast":
					var spell_name: String = instruction.get(
						"spell",
						""
					)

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

	_next_color = (
		GameManager.pick_random_color()
		if spell_name == "platforms_spell"
		else ""
	)

	_warning.set_shader_parameter(
		"new_color",
		ScreenTransition.COLOR_TINTS.get(_next_color, Color.WHITE)
	)
	if _next_color != "":
		_anticipation_player.play()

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

	_spell_player.play()

	match spell_name:
		"downward_projectile":
			await _downward_attack.execute(self, token)

		"side_projectile":
			await _side_attack.execute(self, token)

		"heatseeker":
			spawn_heatseeker()

		"platforms_spell":
			spawn_platforms_spell()

		_:
			push_warning("Unknown Chameleon spell: " + spell_name)


# --------------------------------------------------
# PLATFORMS SPELL
# --------------------------------------------------

func spawn_platforms_spell() -> void:
	if platforms_spell_scene == null:
		_sweep_to_color(_next_color)
		return

	var spell := platforms_spell_scene.instantiate() as Node2D

	if spell == null:
		push_error("Chameleon: Platforms spell root must be Node2D!")
		_sweep_to_color(_next_color)
		return

	spell.set("next_color", _next_color)

	_spell_parent().add_child(spell)

	spell.global_position = attack_point.global_position


func _sweep_to_color(color_name: String) -> void:
	while ScreenTransition.is_busy():
		await ScreenTransition.sweep_finished
	ScreenTransition.sweep(GameManager.randomize_color.bind(color_name))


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

	# Interrupt any active attack.
	action_token += 1
	_anticipation_player.stop()

	velocity.x = 0.0

	GameManager.protect_player(12.0)

	# If already recovering, let the recovery finish.
	# Otherwise, play the death animation normally.
	if not is_recovering:
		_play_death_animation()


func _play_death_animation() -> void:
	if _death_started:
		return
	_death_started = true

	await get_tree().create_timer(0.3).timeout

	if not is_inside_tree():
		return

	sprite.play("death")

	await sprite.animation_finished

	if not is_inside_tree():
		return

	sprite.stop()

	sprite.frame = sprite.sprite_frames.get_frame_count("death") - 1

	await get_tree().create_timer(0.8).timeout

	if not is_inside_tree():
		return

	boss_defeated.emit()
