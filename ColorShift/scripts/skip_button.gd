extends CanvasLayer

const MenuStyle := preload("res://scripts/menu_style.gd")
const MARGIN := 24
const SIZE := Vector2(160, 48)

var _used := false
var _button: Button


func _init() -> void:
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_button = Button.new()
	_button.text = "Skip >>"
	_button.theme = MenuStyle.get_theme()
	_button.custom_minimum_size = SIZE
	_button.focus_mode = Control.FOCUS_NONE
	_button.pressed.connect(_skip)
	add_child(_button)
	_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, MARGIN)
	_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	Dialogic.timeline_ended.connect(queue_free, CONNECT_ONE_SHOT)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled() # que no abra la pausa
		_skip()


func _skip() -> void:
	if _used:
		return
	_used = true
	_button.hide()
	Dialogic.end_timeline(true)
