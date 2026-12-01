extends SnakeState
class_name SnakeChase

@export var chase_speed: float = 180.0
@export var turn_threshold: float = 12.0

var player: Node2D
var walk_state: SnakeWalk


func enter():
	# La serpiente es el padre de la máquina de estados.
	snake = get_parent().get_parent() as CharacterBody2D

	# Buscar automáticamente el AnimatedSprite2D.
	if snake:
		sprite = snake.find_child("Sprite2D", true, false) as AnimatedSprite2D

	# Buscar SnakeWalk dentro de la máquina.
	walk_state = get_parent().get_node_or_null("SnakeWalk") as SnakeWalk

	# Buscar al jugador.
	find_player()

	play_animation("walk")


func exit():
	pass


func update(_delta):
	pass


func physics_update(delta):
	if not snake:
		return

	if not is_instance_valid(player):
		find_player()

	if not is_instance_valid(player):
		Transitioned.emit(self, "SnakeWalk")
		return

	if not walk_state:
		return

	# Calcular distancia horizontal y vertical.
	var distance_x: float = player.global_position.x - snake.global_position.x
	var distance_y: float = snake.global_position.y - player.global_position.y

	# Comprobar rango de persecución.
	if abs(distance_x) > walk_state.chase_range:
		Transitioned.emit(self, "SnakeWalk")
		return

	# Same vertical rule as SnakeWalk: same floor/above, never clearly below.
	if distance_y > maxf(walk_state.max_chase_height, SAME_LEVEL_TOLERANCE):
		Transitioned.emit(self, "SnakeWalk")
		return
	if distance_y < -SAME_LEVEL_TOLERANCE:
		Transitioned.emit(self, "SnakeWalk")
		return

	# Calcular dirección hacia el jugador.
	var direction: float = sign(distance_x)

	# Moverse horizontalmente.
	snake.velocity.x = direction * chase_speed

	# Girar el sprite dependiendo de dónde esté el jugador.
	if direction != 0 and is_instance_valid(sprite):
		sprite.flip_h = direction < 0

	# Aplicar gravedad y movimiento.
	apply_gravity(delta)
	snake.move_and_slide()


func find_player():
	player = get_tree().get_first_node_in_group("player") as Node2D
