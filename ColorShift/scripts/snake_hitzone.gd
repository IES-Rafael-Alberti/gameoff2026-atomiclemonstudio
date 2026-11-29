extends Node2D

# Velocidad con la que el jugador resbala fuera del cuerpo tras el pisotón.
@export var resbale_velocidad: float = 280.0

var jugador_encima: CharacterBody2D = null


func _ready() -> void:
	var area := get_node_or_null("Area2D") as Area2D
	if area and not area.body_exited.is_connected(_on_area_2d_body_exited):
		area.body_exited.connect(_on_area_2d_body_exited)


func _on_area_2d_body_entered(body) -> void:
	if not body.is_in_group("player"):
		return

	var enemigo: Node = get_parent()

	# Segunda entrada: el jugador acaba de caer sobre la serpiente aturdida
	# después del rebote. Lo marcamos para resbalar hacia el borde más cercano.
	if enemigo.get("siendo_pisado") == true:
		jugador_encima = body as CharacterBody2D
		return

	enemigo.set("siendo_pisado", true)

	# Mini salto en el jugador, como al pisar un Goomba.
	if body is CharacterBody2D:
		var jugador: CharacterBody2D = body
		var maquina_jugador: Node = jugador.get_node_or_null("StateMachine")
		if maquina_jugador and maquina_jugador.has_method("change_state"):
			maquina_jugador.change_state("jumpstate")

		var fuerza: float = 320.0
		var valor_rebote: Variant = enemigo.get("pisoteo_rebote")
		if valor_rebote != null:
			fuerza = float(valor_rebote)
		# Se aplica después del change_state porque JumpState.enter() fija -450.
		jugador.velocity.y = -absf(fuerza)

	var maquina: Node = enemigo.get_node_or_null("SnakeState")

	# La serpiente no muere: se aturde y vuelve a andar al terminar.
	if maquina and maquina.has_method("transition_to"):
		maquina.transition_to("SnakeStun")
	else:
		push_error("Snake: no se encontró SnakeState para el golpe.")


func _on_area_2d_body_exited(body) -> void:
	if body == jugador_encima:
		jugador_encima = null


func _physics_process(delta: float) -> void:
	if not is_instance_valid(jugador_encima):
		return

	# El lado se decide por dónde cayó el jugador sobre el cuerpo. usamos
	# move_and_collide porque los estados del jugador sobrescriben velocity.x.
	var enemigo: Node2D = get_parent() as Node2D
	var diferencia: float = jugador_encima.global_position.x - enemigo.global_position.x
	var lado: float = 1.0 if diferencia >= 0.0 else -1.0
	jugador_encima.move_and_collide(
		Vector2(lado * resbale_velocidad * delta, 0.0)
	)
