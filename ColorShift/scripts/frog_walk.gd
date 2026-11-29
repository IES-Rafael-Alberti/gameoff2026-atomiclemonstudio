
extends FrogState
class_name FrogWalk

@export_group("Movimiento (configurar en Frog)")
@export var move_speed: float = 40.0
@export var jump_height: float = 300.0
@export var move_direction: Vector2 = Vector2.LEFT

@export_group("Patrulla (configurar en Frog)")
@export_enum("Distancia", "Markers") var patrol_mode: int = 0
@export var patrol_distance: float = 200.0
@export var left_limit: Node2D
@export var right_limit: Node2D

@export_group("Detección (configurar en Frog)")
@export var chase_range: float = 150.0
@export var max_chase_height: float = 100.0

var player: CharacterBody2D
var patrol_center_x: float = 0.0


func enter():
	if frog:
		sprite = frog.find_child("Sprite2D", true, false) as AnimatedSprite2D
	
	play_animation("walk")
	setup_hop_animation()

	player = get_tree().get_first_node_in_group("player")


func exit():
	pass


func update(_delta):
	pass


func physics_update(delta):
	if not frog:
		return

	# Buscar al jugador si todavía no lo tenemos.
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")

	# Comprobar si el jugador está cerca.
	if can_chase_player():
		print("WALK: Jugador detectado. Activando CHASE")
		Transitioned.emit(self, "FrogChase")
		return
	
	# Comprobar los límites de patrulla.
	check_patrol_limits()

	# Movimiento horizontal.
	frog.velocity.x = move_direction.x * move_speed

	# Actualizar orientación.
	update_sprite_direction()

	apply_gravity(delta)

	frog.move_and_slide()

	# Si un bloque impide llegar al límite de patrulla, dar la vuelta.
	# Sin esto la rana empuja eternamente contra la pared y parece pillada.
	if frog.is_on_wall():
		move_direction = -move_direction
		update_sprite_direction()


func check_patrol_limits():
	var limite_izquierdo: float
	var limite_derecho: float

	if patrol_mode == 0:
		# Modo Distancia: límites fijos alrededor del punto donde se colocó Frog.
		limite_izquierdo = patrol_center_x - patrol_distance * 0.5
		limite_derecho = patrol_center_x + patrol_distance * 0.5
	else:
		# Modo Markers: los Marker2D deben estar en el nivel, no dentro de Frog.
		if not left_limit or not right_limit:
			return
		limite_izquierdo = left_limit.global_position.x
		limite_derecho = right_limit.global_position.x

	if frog.global_position.x <= limite_izquierdo:
		move_direction = Vector2.RIGHT

	elif frog.global_position.x >= limite_derecho:
		move_direction = Vector2.LEFT


func can_chase_player() -> bool:
	if not is_instance_valid(player):
		return false

	# Distancia horizontal.
	var horizontal_distance = abs(
		player.global_position.x - frog.global_position.x
	)

	# Diferencia vertical: positiva si el jugador está encima.
	var vertical_distance = frog.global_position.y - player.global_position.y

	# Debe estar dentro del rango horizontal.
	if horizontal_distance > chase_range:
		return false

	# Si está demasiado alto, no lo persigue.
	if vertical_distance > max_chase_height:
		return false

	return true


func update_sprite_direction():
	if sprite:
		sprite.flip_h = move_direction.x < 0
