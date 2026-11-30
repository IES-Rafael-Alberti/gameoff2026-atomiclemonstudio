extends Node2D

@export var source_scene: PackedScene
@export var sprite_path: NodePath
@export var sprite_scale := 1.0
@export var walk_right_animation: StringName = &"walk"
@export var walk_left_animation: StringName = &"" # Vacío: se usa flip_h
@export var hop_right_animation: StringName = &"" # Vacío: no salta
@export var hop_left_animation: StringName = &"" # Vacío: se usa flip_h
@export var idle_animation: StringName = &"" # Vacío: no se para
@export var walk_speed := 30.0 # 0 para quedarse quieto
@export var min_x := 40.0
@export var max_x := 1326.0
@export var start_x := -80.0
@export var start_direction := 1
@export var ground_y := 680.0
@export var walk_time := Vector2(2.0, 4.0)
@export var pause_time := Vector2(1.0, 2.0)
@export var pause_chance := 0.0
@export var hop_chance := 0.0
@export var hop_distance := 120.0
@export var hop_height := 60.0
@export var hop_duration := 0.9
@export var show_time := 0.0 # Con hide_time > 0 aparece y desaparece en bucle
@export var hide_time := 0.0

enum { WALK, PAUSE, HOP }

var _sprite: AnimatedSprite2D
var _frames: SpriteFrames
var _rng := RandomNumberGenerator.new()
var _active := false
var _state := WALK
var _direction := 1
var _timer := 0.0
var _hop_t := 0.0
var _cycle_shown := true
var _cycle_timer := 0.0


func _ready() -> void:
	_rng.randomize()
	var source := source_scene.instantiate() # Sin añadir al árbol
	_frames = (source.get_node(sprite_path) as AnimatedSprite2D).sprite_frames.duplicate() as SpriteFrames
	source.free()
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = _frames
	_sprite.scale = Vector2.ONE * sprite_scale
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.position.y = -_frames.get_frame_texture(walk_right_animation, 0).get_height() * sprite_scale / 2.0 # Pies en ground_y
	add_child(_sprite)
	visible = false


func start() -> void:
	position = Vector2(start_x, ground_y)
	_direction = start_direction
	_active = true
	visible = true
	_cycle_shown = true
	_cycle_timer = show_time
	_begin_walk()


func _process(delta: float) -> void:
	if not _active:
		return
	_update_cycle(delta)
	match _state:
		WALK: _walk(delta)
		PAUSE: _pause(delta)
		HOP: _hop(delta)


func _walk(delta: float) -> void:
	if walk_speed > 0.0:
		position.x += _direction * walk_speed * delta
		if (_direction > 0 and position.x >= max_x) or (_direction < 0 and position.x <= min_x):
			_direction = -_direction
			_play_move(walk_right_animation, walk_left_animation)
	_timer -= delta
	if _timer > 0.0:
		return
	if _can_hop() and _rng.randf() < hop_chance and _room_for_hop():
		_begin_hop()
	elif idle_animation != &"" and _rng.randf() < pause_chance:
		_state = PAUSE
		_timer = _rng.randf_range(pause_time.x, pause_time.y)
		_sprite.speed_scale = 1.0
		_sprite.play(idle_animation)
	else:
		if walk_speed > 0.0 and _rng.randf() < 0.3:
			_direction = -_direction
		_begin_walk()


func _pause(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_begin_walk()


func _hop(delta: float) -> void:
	_hop_t += delta / hop_duration
	position.x += _direction * hop_distance / hop_duration * delta
	position.y = ground_y - sin(PI * minf(_hop_t, 1.0)) * hop_height
	if _hop_t >= 1.0:
		position.y = ground_y
		_begin_walk()


func _begin_walk() -> void:
	_state = WALK
	_timer = _rng.randf_range(walk_time.x, walk_time.y)
	_play_move(walk_right_animation, walk_left_animation)


func _begin_hop() -> void:
	_state = HOP
	_hop_t = 0.0
	var anim := hop_left_animation if _direction < 0 and hop_left_animation != &"" else hop_right_animation
	_play_move(hop_right_animation, hop_left_animation)
	_sprite.speed_scale = _anim_length(anim) / hop_duration # Una animación de salto completa por salto


func _play_move(right_name: StringName, left_name: StringName) -> void:
	var use_left := _direction < 0 and left_name != &""
	_sprite.flip_h = _direction < 0 and not use_left
	_sprite.speed_scale = 1.0
	_sprite.play(left_name if use_left else right_name)


func _can_hop() -> bool:
	return hop_right_animation != &""


func _room_for_hop() -> bool:
	var target := position.x + _direction * hop_distance
	return target >= min_x and target <= max_x


func _anim_length(anim: StringName) -> float:
	return _frames.get_frame_count(anim) / maxf(_frames.get_animation_speed(anim), 0.001)


func _update_cycle(delta: float) -> void:
	if hide_time <= 0.0:
		return
	_cycle_timer -= delta
	if _cycle_timer <= 0.0:
		_cycle_shown = not _cycle_shown
		_cycle_timer = show_time if _cycle_shown else hide_time
		_sprite.visible = _cycle_shown
