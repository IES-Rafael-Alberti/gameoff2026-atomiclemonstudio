extends SnakeState
class_name SnakeStun

# Tiempo que la serpiente se queda aturdida tras el pisotón.
@export var duracion: float = 3.0

var tiempo_transcurrido: float = 0.0


func enter():
	if snake:
		snake.velocity = Vector2.ZERO
		snake.set("siendo_pisado", true)

	tiempo_transcurrido = 0.0

	# La animación "stun" lleva el frame 3 de "hit" con estrellas en la cabeza.
	# Como están dibujadas dentro del sprite, siguen a flip_h automáticamente.
	play_animation("stun")


func exit():
	pass


func update(_delta):
	pass


func physics_update(delta):
	if not snake:
		return

	# Aturdida: sin movimiento horizontal, pero con gravedad para no flotar.
	snake.velocity.x = 0.0
	apply_gravity(delta)
	snake.move_and_slide()

	tiempo_transcurrido += delta

	if tiempo_transcurrido >= duracion:
		snake.set("siendo_pisado", false)
		Transitioned.emit(self, "SnakeWalk")
