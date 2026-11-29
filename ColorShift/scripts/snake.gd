@tool
extends CharacterBody2D
class_name Snake

# ---------------------------------------------------------------------------
# Designer configuration.
# These variables are shown/hidden in the Inspector depending on the mode.
# ---------------------------------------------------------------------------
var patrol_mode: int = 0            # 0 = Distance, 1 = Markers
var patrol_distance: float = 200.0 # Total patrol span in px, centred on the spawn point (Distance mode)
var patrol_start: int = 1          # 0 = Left, 1 = Right
var patrol_left: NodePath = NodePath("")
var patrol_right: NodePath = NodePath("")
var stomped: bool = false

var movement_speed: float = 100.0
var detection_range: float = 200.0
var detection_height: float = 80.0
var detection_speed: float = 180.0
var stomp_bounce: float = 100.0
var stomp_slide: float = 280.0
var stun_duration: float = 3.0


func _get_property_list() -> Array[Dictionary]:
	var props: Array[Dictionary] = []

	props.append({
		"name": "Patrol",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "patrol_"
	})
	props.append({
		"name": "patrol_mode",
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_ENUM,
		"hint_string": "Distance,Markers",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	if patrol_mode == 0:
		props.append({
			"name": "patrol_distance",
			"type": TYPE_FLOAT,
			"hint": PROPERTY_HINT_RANGE,
			"hint_string": "16,2000,1,px total",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})
		props.append({
			"name": "patrol_start",
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": "Left,Right",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})
	else:
		props.append({
			"name": "patrol_left",
			"type": TYPE_NODE_PATH,
			"hint": PROPERTY_HINT_NODE_PATH_VALID_TYPES,
			"hint_string": "Marker2D",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})
		props.append({
			"name": "patrol_right",
			"type": TYPE_NODE_PATH,
			"hint": PROPERTY_HINT_NODE_PATH_VALID_TYPES,
			"hint_string": "Marker2D",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})

	props.append({
		"name": "Movement",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "movement_"
	})
	props.append({
		"name": "movement_speed",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "1,600,1,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	props.append({
		"name": "Detection",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "detection_"
	})
	props.append({
		"name": "detection_range",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0,2000,1,px",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "detection_height",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0,1000,1,px",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "detection_speed",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "1,600,1,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	props.append({
		"name": "Stomp",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "stomp_"
	})
	props.append({
		"name": "stomp_bounce",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "80,800,10,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "stomp_slide",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0,600,10,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "Stun",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "stun_"
	})
	props.append({
		"name": "stun_duration",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0.5,10,0.5,s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	return props


func _set(property: StringName, value: Variant) -> bool:
	match property:
		"patrol_mode":
			var changed: bool = patrol_mode != value
			patrol_mode = value
			if changed:
				notify_property_list_changed()
				update_configuration_warnings()
			return true
		"patrol_distance":
			patrol_distance = value
			return true
		"patrol_start":
			patrol_start = value
			return true
		"patrol_left":
			patrol_left = value
			update_configuration_warnings()
			return true
		"patrol_right":
			patrol_right = value
			update_configuration_warnings()
			return true
		"movement_speed":
			movement_speed = value
			return true
		"detection_range":
			detection_range = value
			return true
		"detection_height":
			detection_height = value
			return true
		"detection_speed":
			detection_speed = value
			return true
		"stomp_bounce":
			stomp_bounce = value
			return true
		"stomp_slide":
			stomp_slide = value
			return true
		"stun_duration":
			stun_duration = value
			return true
	return false


func _get(property: StringName) -> Variant:
	match property:
		"patrol_mode":
			return patrol_mode
		"patrol_distance":
			return patrol_distance
		"patrol_start":
			return patrol_start
		"patrol_left":
			return patrol_left
		"patrol_right":
			return patrol_right
		"movement_speed":
			return movement_speed
		"detection_range":
			return detection_range
		"detection_height":
			return detection_height
		"detection_speed":
			return detection_speed
		"stomp_bounce":
			return stomp_bounce
		"stomp_slide":
			return stomp_slide
		"stun_duration":
			return stun_duration
	return null


func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if patrol_mode == 1:
		var left_marker: Node2D = null
		var right_marker: Node2D = null
		if not patrol_left.is_empty():
			left_marker = get_node_or_null(patrol_left) as Node2D
		if not patrol_right.is_empty():
			right_marker = get_node_or_null(patrol_right) as Node2D

		if not is_instance_valid(left_marker) or not is_instance_valid(right_marker):
			warnings.append("Markers mode: use 'Patrol Left' and 'Patrol Right' to pick two Marker2D nodes from the level.")
		elif left_marker.get_parent() == self or right_marker.get_parent() == self:
			warnings.append("Marker2D nodes must not be children of Snake; place them as siblings in the level.")
		elif left_marker.global_position.x >= right_marker.global_position.x:
			warnings.append("'Patrol Left' must be placed to the left of 'Patrol Right'.")
	return warnings


# Runs before the states' _ready() so the FSM starts with the designer's values.
func _enter_tree() -> void:
	if Engine.is_editor_hint():
		return

	var fsm: Node = get_node_or_null("SnakeState")
	var walk: Node = get_node_or_null("SnakeState/SnakeWalk")
	var chase: Node = get_node_or_null("SnakeState/SnakeChase")
	var stun: Node = get_node_or_null("SnakeState/SnakeStun")
	var hitzone: Node = get_node_or_null("Hitzone")

	var left_marker: Node2D = null
	var right_marker: Node2D = null
	if not patrol_left.is_empty():
		left_marker = get_node_or_null(patrol_left) as Node2D
	if not patrol_right.is_empty():
		right_marker = get_node_or_null(patrol_right) as Node2D

	if fsm and walk and fsm.get("initial_snakestate") == null:
		fsm.set("initial_snakestate", walk)

	if walk:
		walk.set("move_speed", movement_speed)
		walk.set("chase_range", detection_range)
		walk.set("max_chase_height", detection_height)
		walk.set("patrol_mode", patrol_mode)
		walk.set("patrol_distance", patrol_distance)
		walk.set("patrol_center_x", global_position.x)
		walk.set("move_direction", Vector2.RIGHT if patrol_start == 1 else Vector2.LEFT)
		walk.set("left_limit", left_marker)
		walk.set("right_limit", right_marker)

	if chase:
		chase.set("chase_speed", detection_speed)

	if hitzone:
		hitzone.set("slide_speed", stomp_slide)

	if stun:
		stun.set("duration", stun_duration)
