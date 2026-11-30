extends Control

const MenuStyle := preload("res://scripts/menu_style.gd")
const MENU_CONTENT_SIZE := Vector2i(1366, 768)

@export var scroll_speed := 60.0
@export var fast_multiplier := 4.0 # Con "jump" o "ui_accept" mantenidos
@export var reveal_fade_time := 2.0
@export var final_hold_time := 15.0
@export var hint_time := 3.0

@onready var clip: Control = $Clip
@onready var roll: VBoxContainer = $Clip/Roll
@onready var thanks: Label = $Clip/Roll/Thanks
@onready var shade: ColorRect = $Shade
@onready var hint: Label = $Hint
@onready var stage: Node2D = $Stage

enum { ROLL, FADING, HOLD }

var _original_content_size := Vector2i.ZERO
var _phase := ROLL
var _scrolled := 0.0
var _hold_left := 0.0
var _hint_left := 0.0
var _finished := false


func _ready() -> void:
	theme = MenuStyle.get_options_theme()
	var window := get_window()
	_original_content_size = window.content_scale_size
	window.content_scale_size = MENU_CONTENT_SIZE
	clip.resized.connect(_center_roll)
	_center_roll()


func _exit_tree() -> void:
	if _original_content_size != Vector2i.ZERO:
		get_window().content_scale_size = _original_content_size


func _process(delta: float) -> void:
	if _hint_left > 0.0:
		_hint_left -= delta
		hint.visible = _hint_left > 0.0
	match _phase:
		ROLL: _roll(delta)
		HOLD:
			_hold_left -= delta
			if _hold_left <= 0.0:
				_finish()


func _roll(delta: float) -> void:
	if roll.size.y <= 0.0:
		return
	var fast := Input.is_action_pressed("jump") or Input.is_action_pressed("ui_accept")
	_scrolled += scroll_speed * delta * (fast_multiplier if fast else 1.0)
	roll.position.y = _roll_y()
	if _scrolled >= _stop_scroll():
		_start_reveal()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()
	elif _is_button_press(event):
		_show_skip_hint() # solo al pulsar otro boton


func _is_button_press(event: InputEvent) -> bool:
	var is_button := event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton
	return is_button and event.is_pressed() and not event.is_echo()


func _show_skip_hint() -> void:
	hint.text = "Press %s to skip" % InputSettings.get_action_text("pause")
	hint.visible = true
	_hint_left = hint_time


# El scroll se para cuando el centro de "Thanks" llega al centro de la pantalla.
func _stop_scroll() -> float:
	return clip.size.y - clip.size.y / 2.0 + thanks.position.y + thanks.size.y / 2.0


func _roll_y() -> float:
	return maxf(clip.size.y - _scrolled, clip.size.y / 2.0 - thanks.position.y - thanks.size.y / 2.0)


func _center_roll() -> void:
	roll.position.x = (clip.size.x - roll.size.x) / 2.0
	roll.position.y = _roll_y()


func _start_reveal() -> void:
	_phase = FADING
	for actor in stage.get_children():
		actor.start()
	var tween := create_tween()
	tween.tween_property(shade, "modulate:a", 0.0, reveal_fade_time)
	tween.finished.connect(_start_hold)


func _start_hold() -> void:
	_phase = HOLD
	_hold_left = final_hold_time


func _finish() -> void:
	if _finished or SceneManager.is_transitioning: # si no, la peticion se perderia
		return
	_finished = true
	SceneManager.change_scene("main_menu")
