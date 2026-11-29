
extends FrogState
class_name FrogDeath


func enter():
	if not frog:
		return

	# Detener completamente el movimiento.
	frog.velocity = Vector2.ZERO

	# El pisotón ya mató a la rana: desactivar su zona letal para que
	# no siga matando al jugador mientras se reproduce la animación.
	var killzone: Node = frog.get_node_or_null("Killzone")
	if killzone:
		var area := killzone.get_node_or_null("Area2D") as Area2D
		if area:
			area.set_deferred("monitoring", false)
			area.set_deferred("monitorable", false)

	# Evitar que la rana siga interactuando.
	frog.set_physics_process(false)

	if sprite:
		sprite.position.y = sprite_ground_y
		sprite.play("death")

		# Esperar a que termine la animación.
		await sprite.animation_finished

	# Eliminar la rana.
	if is_instance_valid(frog):
		frog.queue_free()


func exit():
	pass


func update(_delta):
	pass


func physics_update(_delta):
	pass
