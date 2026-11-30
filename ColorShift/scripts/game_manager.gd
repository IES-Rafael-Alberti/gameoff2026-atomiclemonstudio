
extends Node

enum Colors { GREY, RED, BLUE, YELLOW }

# Color order of each wheel, as drawn in its sprite: the active color is on
# top and every Shift turns the wheel to the next one.
const WHEEL_ORDER := {
	1: [Colors.GREY, Colors.YELLOW, Colors.BLUE, Colors.RED],
	2: [Colors.GREY, Colors.RED, Colors.BLUE, Colors.YELLOW],
}

var wheel_1_color: Colors = Colors.GREY
var wheel_2_color: Colors = Colors.GREY
var actual_color: String = "GREY"
# The left wheel (wheel 2) is unlocked by its level 4 pickup. Both wheels start
# on GREY (the transparent slot), so every level begins with the neutral color.
var has_second_wheel: bool = false
var current_level_number: int = 0
var shift_cooldown_remaining: float = 0.0
const BOSS_SHIFT_COOLDOWN := 0.5
signal color_changed(color: String)
signal shift_cooldown_changed(remaining: float)

var player_has_key: bool = false
var master_volume: float = 1.0
var sfx_volume: float = 1.0
var music_volume: float = 1.0

var color_blind_mode: String = "Normal"

const number_of_carrots: int = 10
var carrots_picked: int = 0
signal carrot_collected
var lives: int = 0 # zanahorias que se gastan como vidas en el jefe
signal lives_changed(lives: int)
var _hurt_cooldown_end: int = 0
const HURT_TIME := 1.0 # invulnerabilidad tras perder una vida
var _hurt_flash := ShaderMaterial.new()
const PROGRESS_SAVE_PATH := "user://collectables.cfg"
var _collected_collectables: Dictionary = {}
var _seen_cutscenes := PackedStringArray()
var unlocked_level: int = 1 # nivel más alto jugable

signal button_pressed_signal


func _ready() -> void:
	_load_progress()
	update_color()
	_hurt_flash.shader = preload("res://shader/replace_color.gdshader") # mismo aviso que BeChamel, en rojo
	_hurt_flash.set_shader_parameter("tolerance", 0.45)
	_hurt_flash.set_shader_parameter("flash", 0.5)
	_hurt_flash.set_shader_parameter("new_color", Color.RED)

func _process(delta: float) -> void:
	if shift_cooldown_remaining <= 0.0:
		return

	shift_cooldown_remaining = maxf(shift_cooldown_remaining - delta, 0.0)
	shift_cooldown_changed.emit(shift_cooldown_remaining)

func configure_for_scene(scene_name: String) -> void:
	lives = carrots_picked # se recargan al entrar o reintentar
	current_level_number = 0
	shift_cooldown_remaining = 0.0
	player_has_key = false # la llave no pasa de un nivel a otro
	shift_cooldown_changed.emit(shift_cooldown_remaining)
	var level_number_text := scene_name.trim_prefix("level_")
	if scene_name.begins_with("level_") and level_number_text.is_valid_int():
		current_level_number = int(level_number_text)
	lives_changed.emit(lives)

func can_use_second_wheel() -> bool:
	return has_second_wheel and (current_level_number == 0 or current_level_number >= 4)

func try_begin_shift() -> bool:
	if current_level_number == 8:
		if shift_cooldown_remaining > 0.0:
			return false
		shift_cooldown_remaining = BOSS_SHIFT_COOLDOWN
		shift_cooldown_changed.emit(shift_cooldown_remaining)
	return true

func change_color(wheel: int) -> void:
	match wheel:
		1:
			wheel_1_color = WHEEL_ORDER[1][(get_wheel_step(1) + 1) % 4]
		2:
			wheel_2_color = WHEEL_ORDER[2][(get_wheel_step(2) + 1) % 4]
		_:
			return

	update_color()


# Position (0-3) of the wheel in its color order.
func get_wheel_step(wheel: int) -> int:
	return WHEEL_ORDER[wheel].find(
		wheel_1_color if wheel == 1 else wheel_2_color
	)


# The left wheel is the right one turned upside down.
func _opposite_of_right_wheel() -> Colors:
	return WHEEL_ORDER[1][(get_wheel_step(1) + 2) % 4]


func obtain_second_wheel() -> void:
	has_second_wheel = true
	wheel_2_color = Colors.GREY
	_save_progress()
	update_color()


func update_color() -> void:
	actual_color = get_color_name()
	print("Color changed: ", actual_color)
	color_changed.emit(actual_color)


func reset_color() -> void:
	# Keep the second wheel unlocked, but put both discs on GREY again.
	wheel_1_color = Colors.GREY
	wheel_2_color = Colors.GREY
	update_color()


func get_color_name() -> String:
	if wheel_1_color == wheel_2_color:
		return Colors.keys()[wheel_1_color]

	if wheel_1_color == Colors.GREY:
		return Colors.keys()[wheel_2_color]

	if wheel_2_color == Colors.GREY:
		return Colors.keys()[wheel_1_color]

	if (wheel_1_color == Colors.RED and wheel_2_color == Colors.YELLOW) or \
			(wheel_1_color == Colors.YELLOW and wheel_2_color == Colors.RED):
		return "ORANGE"

	if (wheel_1_color == Colors.RED and wheel_2_color == Colors.BLUE) or \
			(wheel_1_color == Colors.BLUE and wheel_2_color == Colors.RED):
		return "PURPLE"

	if (wheel_1_color == Colors.YELLOW and wheel_2_color == Colors.BLUE) or \
			(wheel_1_color == Colors.BLUE and wheel_2_color == Colors.YELLOW):
		return "GREEN"

	return Colors.keys()[wheel_1_color]


# --------------------------------------------------
# RANDOM COLOR
# --------------------------------------------------

func pick_random_color() -> String:
	var possible_colors: Array[String] = [
		"GREY",
		"RED",
		"BLUE",
		"YELLOW"
	]

	# Mixed colors are only available after obtaining the second wheel.
	if has_second_wheel:
		possible_colors.append_array([
			"ORANGE",
			"PURPLE",
			"GREEN"
		])

	# Avoid selecting the current color.
	possible_colors.erase(get_color_name())

	if possible_colors.is_empty():
		return ""

	return possible_colors.pick_random()


func randomize_color(selected_color: String = "") -> void:
	if selected_color == "":
		selected_color = pick_random_color()
	if selected_color == "":
		return

	match selected_color:
		"GREY":
			wheel_1_color = Colors.GREY
			wheel_2_color = Colors.GREY

		"RED":
			wheel_1_color = Colors.RED
			wheel_2_color = Colors.GREY

		"BLUE":
			wheel_1_color = Colors.BLUE
			wheel_2_color = Colors.GREY

		"YELLOW":
			wheel_1_color = Colors.YELLOW
			wheel_2_color = Colors.GREY

		"ORANGE":
			wheel_1_color = Colors.RED
			wheel_2_color = Colors.YELLOW

		"PURPLE":
			wheel_1_color = Colors.RED
			wheel_2_color = Colors.BLUE

		"GREEN":
			wheel_1_color = Colors.YELLOW
			wheel_2_color = Colors.BLUE

	update_color()


func button_pressed(button_id: int) -> void:
	button_pressed_signal.emit(button_id)

func is_collectable_collected(collectable_id: String) -> bool:
	return _collected_collectables.has(collectable_id)

func protect_player(seconds: float) -> void:
	_hurt_cooldown_end = maxi(_hurt_cooldown_end, Time.get_ticks_msec() + int(seconds * 1000.0))

func is_cutscene_seen(cutscene_name: String) -> bool:
	return _seen_cutscenes.has(cutscene_name)

func mark_cutscene_seen(cutscene_name: String) -> void:
	if cutscene_name.is_empty() or is_cutscene_seen(cutscene_name):
		return
	_seen_cutscenes.append(cutscene_name)
	_save_progress()

func complete_level(level: int) -> void:
	if level < 1 or level < unlocked_level:
		return
	unlocked_level = level + 1
	_save_progress()

func hurt_player(player: Node, amount: int) -> void:
	if Time.get_ticks_msec() < _hurt_cooldown_end:
		return
	_hurt_cooldown_end = Time.get_ticks_msec() + int(HURT_TIME * 1000.0)
	lives -= amount
	if lives < 0: # sin zanahorias que gastar
		player.get_node("StateMachine").change_state("deathstate")
	else:
		lives_changed.emit(lives)
		MusicAndSounds.play_crunch()
		_flash_hurt(player.get_node("%PlayerSkin"))

func _flash_hurt(skin: CanvasItem) -> void:
	skin.material = _hurt_flash
	await get_tree().create_timer(HURT_TIME).timeout
	if is_instance_valid(skin):
		skin.material = null

func collect_carrot(collectable_id: String) -> bool:
	if is_collectable_collected(collectable_id):
		return false

	_collected_collectables[collectable_id] = true
	carrots_picked = mini(_collected_collectables.size(), number_of_carrots)
	_save_progress()
	carrot_collected.emit()
	return true

func _load_progress() -> void:
	var config := ConfigFile.new()
	var error := config.load(PROGRESS_SAVE_PATH)
	if error == ERR_FILE_NOT_FOUND:
		return
	if error != OK:
		push_error("GameManager: no se pudo cargar el progreso (código %d)." % error)
		return

	var saved_ids: PackedStringArray = config.get_value("collectables", "collected", PackedStringArray())
	for collectable_id in saved_ids:
		_collected_collectables[collectable_id] = true
	carrots_picked = mini(_collected_collectables.size(), number_of_carrots)
	has_second_wheel = config.get_value("progress", "second_wheel_unlocked", false)
	_seen_cutscenes = config.get_value("progress", "seen_cutscenes", PackedStringArray())
	unlocked_level = config.get_value("progress", "unlocked_level", 1)

func _save_progress() -> void:
	var config := ConfigFile.new()
	var error := config.load(PROGRESS_SAVE_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("GameManager: no se pudo leer el progreso (código %d)." % error)
		return

	var saved_ids := PackedStringArray()
	for collectable_id in _collected_collectables:
		saved_ids.append(collectable_id)
	config.set_value("collectables", "collected", saved_ids)
	config.set_value("progress", "second_wheel_unlocked", has_second_wheel)
	config.set_value("progress", "seen_cutscenes", _seen_cutscenes)
	config.set_value("progress", "unlocked_level", unlocked_level)

	error = config.save(PROGRESS_SAVE_PATH)
	if error != OK:
		push_error("GameManager: no se pudo guardar el progreso (código %d)." % error)
