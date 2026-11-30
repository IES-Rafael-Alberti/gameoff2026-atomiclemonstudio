extends Node2D


func _on_area_2d_body_entered(body) -> void:
	if not body.is_in_group("player"):
		return

	var rana: Node = get_parent()
	if rana.get("stomped") == true:
		return
	rana.set("stomped", true)

	# Mini salto en el jugador, como al pisar un Goomba.
	if body is CharacterBody2D:
		var jugador: CharacterBody2D = body
		MusicAndSounds.play_stomp_bounce()
		var maquina_jugador: Node = jugador.get_node_or_null("StateMachine")
		if maquina_jugador and maquina_jugador.has_method("change_state"):
			maquina_jugador.change_state("jumpstate")

		var fuerza: float = 320.0
		var valor_rebote: Variant = rana.get("stomp_bounce")
		if valor_rebote != null:
			fuerza = float(valor_rebote)
		# Se aplica después del change_state porque JumpState.enter() fija -450.
		jugador.velocity.y = -absf(fuerza)

	var maquina: Node = rana.get_node_or_null("FrogState")

	# Usar la animación de muerte de la máquina de estados.
	# Si por cualquier motivo no está, se mantiene el borrado directo.
	if maquina and maquina.has_method("transition_to"):
		maquina.transition_to("FrogDeath")
	else:
		rana.queue_free()
