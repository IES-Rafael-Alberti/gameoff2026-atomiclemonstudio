extends Node

signal scene_change_started(scene_name: String)
signal scene_changed(scene_name: String)

const FADE_TIME := 0.5

# A single place to register scenes: name -> path
const SCENES := {
	"dialogue_intro": "res://scenes/dialogue_intro.tscn",
	"main_menu": "res://scenes/main_menu.tscn",
	"pause_menu": "res://scenes/pause_menu.tscn",
	"options_menu": "res://scenes/options_menu.tscn",
	"demo_level": "res://scenes/demo_level.tscn",
	"level_1": "res://scenes/level_1.tscn",
	"level_2": "res://scenes/level_2.tscn",
	"level_3": "res://scenes/level_3.tscn",
	"level_4": "res://scenes/level_4.tscn",
	"level_5": "res://scenes/level_5.tscn",
	"level_6": "res://scenes/level_6.tscn",
	"level_7": "res://scenes/level_7.tscn",
	"level_8": "res://scenes/level_8.tscn",
	"level_color_test": "res://scenes/level_color_test.tscn",
	"level_select": "res://scenes/level_select.tscn",
	"credits": "res://scenes/credits.tscn",
}

var current_scene_name: String = ""
var is_transitioning: bool = false

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect


func _ready() -> void:
	# Ensure the fade effect works even while the game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_configure_starting_scene")

	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 101 # above any HUD
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color.BLACK
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.modulate.a = 0.0
	_fade_layer.add_child(_fade_rect)

func _configure_starting_scene() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return

	current_scene_name = scene.scene_file_path.get_file().get_basename()
	GameManager.configure_for_scene(current_scene_name)

func change_scene(scene_name: String) -> void:
	var key := scene_name.to_lower()

	if not SCENES.has(key):
		push_error("SceneManager: la escena '%s' no estÃ¡ registrada." % scene_name)
		return
	if is_transitioning:
		return

	is_transitioning = true
	scene_change_started.emit(key)

	await _fade_to(1.0)

	# Every level starts with the transparent (GREY) wheel, even if the player
	# already has the second wheel. Menus keep whatever color was active.
	if _is_level_scene(key):
		GameManager.configure_for_scene(key)
		GameManager.reset_color()

	var error := get_tree().change_scene_to_file(SCENES[key])
	if error != OK:
		push_error("SceneManager: error al cargar '%s' (cÃ³digo %d)." % [key, error])
	else:
		current_scene_name = key

	# change_scene_to_file is deferred: we wait for the new scene to be ready
	await get_tree().process_frame
	await get_tree().process_frame

	await _fade_to(0.0)

	is_transitioning = false
	if error == OK:
		scene_changed.emit(key)


func reload_scene() -> void:
	if is_transitioning:
		return
	is_transitioning = true

	# Reset level also reset the color filter
	GameManager.configure_for_scene(current_scene_name)
	GameManager.reset_color()

	await _fade_to(1.0)
	get_tree().reload_current_scene()
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0)

	is_transitioning = false


func cover_screen() -> void:
	_fade_rect.modulate.a = 1.0


func get_current_scene() -> String:
	return current_scene_name


func _is_level_scene(key: String) -> bool:
	return key != "level_select" and (key == "demo_level" or key.begins_with("level_"))


func _fade_to(target_alpha: float) -> void:
	# While a fade is in progress, mouse input is blocked
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(_fade_rect, "modulate:a", target_alpha, FADE_TIME)
	await tween.finished
	if target_alpha == 0.0:
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
