
extends Node

## Keeps the player out of solid tiles that appear on top of it after a color
## change and restarts the level if the player leaves the level. With the room
## camera the level is every room holding tiles; with a fixed camera it is the
## view.

const BODY_INSET := 1.5
const SEARCH_STEP_FINE := 2.0
const SEARCH_RADIUS_FINE := 96.0
const SEARCH_STEP_MEDIUM := 8.0
const SEARCH_RADIUS_MEDIUM := 384.0
const SEARCH_STEP_COARSE := 16.0
const SEARCH_RADIUS_COARSE := 1280.0

@export var resolve_on_color_change: bool = true
@export var restart_when_outside: bool = true
@export var outside_margin: float = 8.0

var _player: CharacterBody2D
var _hitbox: CollisionShape2D
var _state_machine: StateMachine

var _body_offset := Vector2.ZERO
var _body_size := Vector2(20.0, 47.0)
var _body_center_offset := Vector2.ZERO

var _solid_polygons: Array[PackedVector2Array] = []
var _polygons_by_layer: Dictionary = {}
var _cache_dirty := true

var _fine_offsets: Array[Vector2] = []
var _medium_offsets: Array[Vector2] = []
var _coarse_offsets: Array[Vector2] = []


func _ready() -> void:
	_player = get_parent() as CharacterBody2D

	if _player == null:
		push_error("PlayerSafety must be a child of a CharacterBody2D.")
		return

	_hitbox = _player.get_node_or_null("PlayerHitbox") as CollisionShape2D
	_state_machine = _player.get_node_or_null("StateMachine") as StateMachine

	_build_body_metrics()

	GameManager.color_changed.connect(_on_color_changed, CONNECT_DEFERRED)


func _exit_tree() -> void:
	if GameManager.color_changed.is_connected(_on_color_changed):
		GameManager.color_changed.disconnect(_on_color_changed)


# --------------------------------------------------
# PHYSICS PROCESS
# --------------------------------------------------

func _physics_process(_delta: float) -> void:
	if _player == null or _is_dead() or not restart_when_outside:
		return

	# Only depends on the position, so it no longer races the camera.
	if not _is_inside_level(_player.global_position):
		_restart_level()


# --------------------------------------------------
# BODY METRICS
# --------------------------------------------------

func _build_body_metrics() -> void:
	var local_rect := Rect2(-_body_size * 0.5, _body_size)

	if _hitbox != null and _hitbox.shape is RectangleShape2D:
		local_rect = (_hitbox.shape as RectangleShape2D).get_rect()

	_body_size = local_rect.size
	_body_offset = local_rect.position
	_body_center_offset = local_rect.position + local_rect.size * 0.5

	if _hitbox != null:
		_body_offset += _hitbox.position
		_body_center_offset += _hitbox.position


# --------------------------------------------------
# COLOR CHANGE
# --------------------------------------------------

func _on_color_changed(_color_name: String) -> void:
	if not resolve_on_color_change or not is_inside_tree() or _is_dead(): # llega diferida al cambiar de nivel
		return

	resolve_overlap()


func _is_body_center_inside_solid() -> bool:
	_ensure_polygon_cache()

	var center := _player.global_position + _body_center_offset

	for polygon in _solid_polygons:
		if Geometry2D.is_point_in_polygon(center, polygon):
			return true

	return false


func resolve_overlap() -> void:
	if _player == null or _hitbox == null:
		return

	_cache_dirty = true
	_ensure_polygon_cache()

	if not _is_body_center_inside_solid():
		return

	var target = _find_nearest_free(_player.global_position)

	if target == null:
		_restart_level()
		return

	_player.global_position = target
	_player.velocity = Vector2.ZERO


# --------------------------------------------------
# SAFE POSITION SEARCH
# --------------------------------------------------

func _find_nearest_free(origin: Vector2):
	if _fine_offsets.is_empty():
		_fine_offsets = _make_search_offsets(SEARCH_STEP_FINE, SEARCH_RADIUS_FINE)

	var result = _search_offsets(_fine_offsets, origin)

	if result != null:
		return result

	if _medium_offsets.is_empty():
		_medium_offsets = _make_search_offsets(SEARCH_STEP_MEDIUM, SEARCH_RADIUS_MEDIUM)

	result = _search_offsets(_medium_offsets, origin)

	if result != null:
		return result

	if _coarse_offsets.is_empty():
		_coarse_offsets = _make_search_offsets(SEARCH_STEP_COARSE, SEARCH_RADIUS_COARSE)

	return _search_offsets(_coarse_offsets, origin)


# Any free spot of the level is valid, even in the next room: the camera
# follows the player there.
func _search_offsets(offsets: Array[Vector2], origin: Vector2):
	for offset in offsets:
		var candidate: Vector2 = origin + offset

		if not _is_body_inside_level(candidate):
			continue

		if _is_position_free(candidate):
			return candidate

	return null


func _is_position_free(world_position: Vector2) -> bool:
	_ensure_polygon_cache()

	var body := _body_rect(world_position)

	var probe := Rect2(
		body.position + Vector2(BODY_INSET, BODY_INSET),
		body.size - Vector2(BODY_INSET * 2.0, BODY_INSET * 2.0)
	)

	for layer in _polygons_by_layer:
		var polygons_by_cell: Dictionary = _polygons_by_layer[layer]
		var cells := _cells_for_rect(layer, probe)

		for x in range(cells.position.x, cells.end.x):
			for y in range(cells.position.y, cells.end.y):
				var cell := Vector2i(x, y)

				if not polygons_by_cell.has(cell):
					continue

				for polygon in polygons_by_cell[cell]:
					if _rect_intersects_polygon(probe, polygon):
						return false

	return true


# --------------------------------------------------
# TILE COLLISION CACHE
# --------------------------------------------------

func _ensure_polygon_cache() -> void:
	if not _cache_dirty:
		return

	_cache_dirty = false
	_solid_polygons.clear()
	_polygons_by_layer.clear()

	for node in get_tree().get_nodes_in_group("tile_layers"):
		var layer := node as TileMapLayer

		if layer == null or not layer.visible or not layer.collision_enabled:
			continue

		if layer.tile_set == null:
			continue

		var polygons_by_cell: Dictionary = {}
		var physics_layers := layer.tile_set.get_physics_layers_count()

		for cell in layer.get_used_cells():
			var data := layer.get_cell_tile_data(cell)

			if data == null:
				continue

			var cell_polygons: Array[PackedVector2Array] = []

			for physics_layer in range(physics_layers):
				for polygon_index in range(data.get_collision_polygons_count(physics_layer)):
					if data.is_collision_polygon_one_way(physics_layer, polygon_index):
						continue

					var points := data.get_collision_polygon_points(physics_layer, polygon_index)

					if points.size() < 3:
						continue

					var world_polygon := PackedVector2Array()

					for point in points:
						world_polygon.append(layer.to_global(layer.map_to_local(cell) + point))

					cell_polygons.append(world_polygon)
					_solid_polygons.append(world_polygon)

			if not cell_polygons.is_empty():
				polygons_by_cell[cell] = cell_polygons

		if not polygons_by_cell.is_empty():
			_polygons_by_layer[layer] = polygons_by_cell


func _cells_for_rect(layer: TileMapLayer, rect: Rect2) -> Rect2i:
	var corners := [
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y)
	]

	var min_cell := Vector2i.ZERO
	var max_cell := Vector2i.ZERO
	var first := true

	for corner in corners:
		var cell := layer.local_to_map(layer.to_local(corner))

		if first:
			min_cell = cell
			max_cell = cell
			first = false
		else:
			min_cell.x = mini(min_cell.x, cell.x)
			min_cell.y = mini(min_cell.y, cell.y)
			max_cell.x = maxi(max_cell.x, cell.x)
			max_cell.y = maxi(max_cell.y, cell.y)

	min_cell -= Vector2i.ONE
	max_cell += Vector2i.ONE

	return Rect2i(min_cell, max_cell - min_cell + Vector2i.ONE)


# --------------------------------------------------
# GEOMETRY
# --------------------------------------------------

func _rect_intersects_polygon(rect: Rect2, polygon: PackedVector2Array) -> bool:
	var bounds := Rect2(polygon[0], Vector2.ZERO)

	for point in polygon:
		bounds = bounds.expand(point)

	if not bounds.intersects(rect):
		return false

	for point in polygon:
		if rect.has_point(point):
			return true

	var corners := [
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y)
	]

	for corner in corners:
		if Geometry2D.is_point_in_polygon(corner, polygon):
			return true

	for i in range(4):
		var from_a: Vector2 = corners[i]
		var to_a: Vector2 = corners[(i + 1) % 4]

		for j in range(polygon.size()):
			var from_b: Vector2 = polygon[j]
			var to_b: Vector2 = polygon[(j + 1) % polygon.size()]

			if Geometry2D.segment_intersects_segment(from_a, to_a, from_b, to_b) != null:
				return true

	return false


# --------------------------------------------------
# SEARCH OFFSETS
# --------------------------------------------------

func _make_search_offsets(step: float, radius: float) -> Array[Vector2]:
	var max_ring := int(ceil(radius / step))
	var radius_squared := radius * radius
	var offsets: Array[Vector2] = []

	for x in range(-max_ring, max_ring + 1):
		for y in range(-max_ring, max_ring + 1):
			if x == 0 and y == 0:
				continue

			var offset := Vector2(x, y) * step

			if offset.length_squared() > radius_squared:
				continue

			offsets.append(offset)

	offsets.sort_custom(_offset_is_closer)

	return offsets


func _offset_is_closer(a: Vector2, b: Vector2) -> bool:
	var distance_a := a.length_squared()
	var distance_b := b.length_squared()

	if not is_equal_approx(distance_a, distance_b):
		return distance_a < distance_b

	var vertical_a := absf(a.y)
	var vertical_b := absf(b.y)

	if not is_equal_approx(vertical_a, vertical_b):
		return vertical_a < vertical_b

	return absf(a.x) < absf(b.x)


# --------------------------------------------------
# PLAYER AND CAMERA BOUNDS
# --------------------------------------------------

func _body_rect(world_position: Vector2) -> Rect2:
	return Rect2(world_position + _body_offset, _body_size)


func _is_inside_level(point: Vector2) -> bool:
	var camera := get_viewport().get_camera_2d()

	if camera != null and camera.has_method("is_inside_level"):
		return camera.is_inside_level(point)

	return _get_play_rect().grow(outside_margin).has_point(point)


# The body is smaller than a room, so checking its corners is enough.
func _is_body_inside_level(world_position: Vector2) -> bool:
	var body := _body_rect(world_position)

	return _is_inside_level(body.position) \
		and _is_inside_level(body.end) \
		and _is_inside_level(Vector2(body.end.x, body.position.y)) \
		and _is_inside_level(Vector2(body.position.x, body.end.y))


func _get_play_rect() -> Rect2:
	var viewport := get_viewport()
	var size := viewport.get_visible_rect().size
	# Levels show 16:9 with side bars: the play area is still the centred 4:3 game.
	size.x = minf(size.x, size.y * 4.0 / 3.0)
	var camera := viewport.get_camera_2d()

	if camera != null:
		size /= camera.zoom

		var center := camera.get_screen_center_position()

		return Rect2(center - size * 0.5, size)

	return Rect2(-size * 0.5, size)


# --------------------------------------------------
# DEATH AND RESTART
# --------------------------------------------------

func _is_dead() -> bool:
	if _state_machine == null or _state_machine.current_state == null:
		return false

	return _state_machine.current_state.name.to_lower() == "deathstate"


func _restart_level() -> void:
	if _is_dead():
		return

	if _state_machine != null:
		_state_machine.change_state("deathstate")
	else:
		SceneManager.reload_scene()
