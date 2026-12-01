extends Node

@export var entry_timeline: String = ""
@export var boss: Node
@export var boss_timeline: String = ""

const CONTENT_SIZE := Vector2i(1366, 768)
# Above ColorDisc sidebars/wheels (80), below ScreenTransition (90) and Pause_Menu (95).
const DIALOGUE_CANVAS_LAYER := 85
const SkipButton := preload("res://scripts/skip_button.gd")

var _paused_scene: Node
var _previous_process_mode: Node.ProcessMode
var _current_timeline := ""
var _dialogue_active := false
var _original_content_size := Vector2i.ZERO
var _credits_after_dialogue := false


func _ready() -> void:
	var window := get_window()
	if window.content_scale_size != CONTENT_SIZE:
		_original_content_size = window.content_scale_size
		window.content_scale_size = CONTENT_SIZE

	process_mode = Node.PROCESS_MODE_ALWAYS

	if boss != null:
		if not boss.has_signal("boss_defeated"):
			push_error("Level dialogue trigger: Assigned boss has no boss_defeated signal.")
		else:
			boss.connect("boss_defeated", _on_boss_defeated, CONNECT_ONE_SHOT)

	if not entry_timeline.is_empty():
		_start_timeline(entry_timeline)


func _exit_tree() -> void:
	if _original_content_size != Vector2i.ZERO:
		var window := get_window()
		if window != null:
			window.content_scale_size = _original_content_size
		_original_content_size = Vector2i.ZERO

	if _dialogue_active:
		_disconnect_dialogue_signals()
		if Dialogic.Styles.has_active_layout_node():
			var layout := Dialogic.Styles.get_layout_node()
			layout.queue_free() # sin remove_child: la raíz puede estar quitando la escena
		var old_timeline := Dialogic.current_timeline
		Dialogic.current_timeline = null
		Dialogic.clear()
		if old_timeline != null:
			old_timeline.clean()
		_paused_scene = null
		_dialogue_active = false
		MusicAndSounds.set_dialogue_music_suppressed(false)


func _on_boss_defeated() -> void:
	if boss_timeline.is_empty():
		return
	if GameManager.is_cutscene_seen(boss_timeline):
		SceneManager.change_scene("credits")
		return
	_credits_after_dialogue = true # guion 3B: tras el diálogo final salen los créditos
	_start_timeline(boss_timeline)


func _start_timeline(timeline: String) -> void:
	if GameManager.is_cutscene_seen(timeline):
		return
	var timeline_path := "res://dialogues/%s.dtl" % timeline
	if not ResourceLoader.exists(timeline_path):
		push_error("Level dialogue trigger: Timeline not found at '%s'." % timeline_path)
		return
	if _dialogue_active:
		push_error("Level dialogue trigger: Cannot start '%s' while another timeline is active." % timeline)
		return

	_paused_scene = get_tree().current_scene
	if _paused_scene == null:
		push_error("Level dialogue trigger: Cannot pause because there is no current scene.")
		return

	_previous_process_mode = _paused_scene.process_mode
	_paused_scene.process_mode = Node.PROCESS_MODE_DISABLED
	_dialogue_active = true
	_current_timeline = timeline
	MusicAndSounds.set_dialogue_music_suppressed(true)
	Dialogic.timeline_ended.connect(_on_timeline_ended, CONNECT_ONE_SHOT)
	if not Dialogic.Styles.style_changed.is_connected(_on_style_changed):
		Dialogic.Styles.style_changed.connect(_on_style_changed)
	add_child(SkipButton.new())
	var layout := Dialogic.start(timeline)
	_apply_dialogue_layer(layout)


func _on_style_changed(_info: Dictionary) -> void:
	if Dialogic.Styles.has_active_layout_node():
		_apply_dialogue_layer(Dialogic.Styles.get_layout_node())


func _apply_dialogue_layer(layout: Node) -> void:
	if not is_instance_valid(layout):
		return
	if "canvas_layer" in layout:
		layout.set("canvas_layer", DIALOGUE_CANVAS_LAYER)
	if layout is CanvasLayer:
		layout.layer = DIALOGUE_CANVAS_LAYER


func _disconnect_dialogue_signals() -> void:
	if Dialogic.timeline_ended.is_connected(_on_timeline_ended):
		Dialogic.timeline_ended.disconnect(_on_timeline_ended)
	if Dialogic.Styles.style_changed.is_connected(_on_style_changed):
		Dialogic.Styles.style_changed.disconnect(_on_style_changed)


func _on_timeline_ended() -> void:
	_disconnect_dialogue_signals()
	GameManager.mark_cutscene_seen(_current_timeline)
	var paused_scene := _paused_scene
	_paused_scene = null
	_dialogue_active = false
	MusicAndSounds.set_dialogue_music_suppressed(false)
	if _credits_after_dialogue:
		SceneManager.cover_screen()
		SceneManager.change_scene("credits")
	elif is_instance_valid(paused_scene):
		paused_scene.process_mode = _previous_process_mode
