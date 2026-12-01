
extends FrogState
class_name FrogWalk

@export_group("Movement (configure in Frog)")
@export var move_speed: float = 80.0
@export var jump_height: float = 300.0
@export var move_direction: Vector2 = Vector2.LEFT

@export_group("Patrol (configure in Frog)")
@export_enum("Distance", "Markers") var patrol_mode: int = 0
@export var patrol_distance: float = 200.0
@export var left_limit: Node2D
@export var right_limit: Node2D

@export_group("Detection (configure in Frog)")
@export var chase_range: float = 200.0
@export var max_chase_height: float = 80.0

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

	# Horizontal movement.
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
		# Distance mode: fixed limits around the point where Frog was placed.
		limite_izquierdo = patrol_center_x - patrol_distance * 0.5
		limite_derecho = patrol_center_x + patrol_distance * 0.5
	else:
		# Markers mode: without both Marker2D nodes, stop instead of walking off.
		if not is_instance_valid(left_limit) or not is_instance_valid(right_limit):
			move_direction = Vector2.ZERO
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

	# Horizontal distance.
	var horizontal_distance = abs(
		player.global_position.x - frog.global_position.x
	)

	# Vertical distance: positive when the player is above the frog.
	var vertical_distance = frog.global_position.y - player.global_position.y

	# Must be inside the horizontal range.
	if horizontal_distance > chase_range:
		return false

	# Chase on the same floor or above, never when the player is clearly below.
	if vertical_distance > maxf(max_chase_height, SAME_LEVEL_TOLERANCE):
		return false
	if vertical_distance < -SAME_LEVEL_TOLERANCE:
		return false

	return true


func update_sprite_direction():
	if sprite:
		sprite.flip_h = move_direction.x < 0
