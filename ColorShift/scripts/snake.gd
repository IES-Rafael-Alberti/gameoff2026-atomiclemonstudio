@tool
extends CharacterBody2D
class_name Snake

# ---------------------------------------------------------------------------
# Configuración del diseñador.
# Estas variables se muestran/ocultan en el inspector según el modo elegido.
# ---------------------------------------------------------------------------
var patrulla_modo: int = 0            # 0 = Distancia, 1 = Markers
var patrulla_distancia: float = 200.0 # Recorrido total en px (modo Distancia)
var patrulla_inicio: int = 1          # 0 = Izquierda, 1 = Derecha
var patrulla_izquierda: Node2D
var patrulla_derecha: Node2D
var siendo_pisado: bool = false

var movimiento_velocidad: float = 60.0
var deteccion_rango: float = 300.0
var deteccion_altura: float = 80.0
var deteccion_velocidad: float = 65.0
var pisoteo_rebote: float = 320.0
var pisoteo_resbale: float = 280.0
var aturdimiento_duracion: float = 3.0


func _get_property_list() -> Array[Dictionary]:
	var props: Array[Dictionary] = []

	props.append({
		"name": "Patrulla",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "patrulla_"
	})
	props.append({
		"name": "patrulla_modo",
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_ENUM,
		"hint_string": "Distancia,Markers",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	if patrulla_modo == 0:
		props.append({
			"name": "patrulla_distancia",
			"type": TYPE_FLOAT,
			"hint": PROPERTY_HINT_RANGE,
			"hint_string": "16,2000,1,px",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})
		props.append({
			"name": "patrulla_inicio",
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": "Izquierda,Derecha",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})
	else:
		props.append({
			"name": "patrulla_izquierda",
			"type": TYPE_OBJECT,
			"class_name": &"Node2D",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})
		props.append({
			"name": "patrulla_derecha",
			"type": TYPE_OBJECT,
			"class_name": &"Node2D",
			"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
		})

	props.append({
		"name": "Movimiento",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "movimiento_"
	})
	props.append({
		"name": "movimiento_velocidad",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "1,600,1,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	props.append({
		"name": "Detección",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "deteccion_"
	})
	props.append({
		"name": "deteccion_rango",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0,2000,1,px",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "deteccion_altura",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0,1000,1,px",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "deteccion_velocidad",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "1,600,1,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	props.append({
		"name": "Pisotón",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "pisoteo_"
	})
	props.append({
		"name": "pisoteo_rebote",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "80,800,10,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "pisoteo_resbale",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0,600,10,px/s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})
	props.append({
		"name": "Aturdimiento",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "aturdimiento_"
	})
	props.append({
		"name": "aturdimiento_duracion",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0.5,10,0.5,s",
		"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_STORAGE
	})

	return props


func _set(property: StringName, value: Variant) -> bool:
	match property:
		"patrulla_modo":
			var cambio: bool = patrulla_modo != value
			patrulla_modo = value
			if cambio:
				notify_property_list_changed()
				update_configuration_warnings()
			return true
		"patrulla_distancia":
			patrulla_distancia = value
			return true
		"patrulla_inicio":
			patrulla_inicio = value
			return true
		"patrulla_izquierda":
			patrulla_izquierda = value
			update_configuration_warnings()
			return true
		"patrulla_derecha":
			patrulla_derecha = value
			update_configuration_warnings()
			return true
		"movimiento_velocidad":
			movimiento_velocidad = value
			return true
		"deteccion_rango":
			deteccion_rango = value
			return true
		"deteccion_altura":
			deteccion_altura = value
			return true
		"deteccion_velocidad":
			deteccion_velocidad = value
			return true
		"pisoteo_rebote":
			pisoteo_rebote = value
			return true
		"pisoteo_resbale":
			pisoteo_resbale = value
			return true
		"aturdimiento_duracion":
			aturdimiento_duracion = value
			return true
	return false


func _get(property: StringName) -> Variant:
	match property:
		"patrulla_modo":
			return patrulla_modo
		"patrulla_distancia":
			return patrulla_distancia
		"patrulla_inicio":
			return patrulla_inicio
		"patrulla_izquierda":
			return patrulla_izquierda
		"patrulla_derecha":
			return patrulla_derecha
		"movimiento_velocidad":
			return movimiento_velocidad
		"deteccion_rango":
			return deteccion_rango
		"deteccion_altura":
			return deteccion_altura
		"deteccion_velocidad":
			return deteccion_velocidad
		"pisoteo_rebote":
			return pisoteo_rebote
		"pisoteo_resbale":
			return pisoteo_resbale
		"aturdimiento_duracion":
			return aturdimiento_duracion
	return null


func _get_configuration_warnings() -> PackedStringArray:
	var avisos := PackedStringArray()
	if patrulla_modo == 1:
		if not is_instance_valid(patrulla_izquierda) or not is_instance_valid(patrulla_derecha):
			avisos.append("Modo Markers: arrastra dos Marker2D del nivel a 'Izquierda' y 'Derecha'.")
		elif patrulla_izquierda.get_parent() == self or patrulla_derecha.get_parent() == self:
			avisos.append("Los Marker2D no deben ser hijos de Snake; colócalos como hermanos en el nivel.")
	return avisos


# Se ejecuta antes de los _ready() de los estados, para que la FSM arranque
# ya con la configuración del diseñador.
func _enter_tree() -> void:
	if Engine.is_editor_hint():
		return

	var fsm: Node = get_node_or_null("SnakeState")
	var walk: Node = get_node_or_null("SnakeState/SnakeWalk")
	var chase: Node = get_node_or_null("SnakeState/SnakeChase")
	var stun: Node = get_node_or_null("SnakeState/SnakeStun")
	var hitzone: Node = get_node_or_null("Hitzone")

	if fsm and walk and fsm.get("initial_snakestate") == null:
		fsm.set("initial_snakestate", walk)

	if walk:
		walk.set("move_speed", movimiento_velocidad)
		walk.set("chase_range", deteccion_rango)
		walk.set("max_chase_height", deteccion_altura)
		walk.set("patrol_mode", patrulla_modo)
		walk.set("patrol_distance", patrulla_distancia)
		walk.set("patrol_center_x", global_position.x)
		walk.set("move_direction", Vector2.RIGHT if patrulla_inicio == 1 else Vector2.LEFT)
		walk.set("left_limit", patrulla_izquierda)
		walk.set("right_limit", patrulla_derecha)

	if chase:
		chase.set("chase_speed", deteccion_velocidad)

	if hitzone:
		hitzone.set("resbale_velocidad", pisoteo_resbale)

	if stun:
		stun.set("duracion", aturdimiento_duracion)
