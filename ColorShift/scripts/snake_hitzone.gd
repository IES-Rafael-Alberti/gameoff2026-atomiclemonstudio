extends Node2D

# Velocidad con la que el jugador resbala fuera del cuerpo tras el pisotón.
@export var slide_speed: float = 280.0

# Tiempo máximo empujando, por si el jugador queda bloqueado contra un muro.
const RESBALE_MAXIMO := 0.6

var jugador_encima: CharacterBody2D = null
var resbale_armado: bool = false
var tiempo_resbale: float = 0.0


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
	if enemigo.get("stomped") == true:
		if body is CharacterBody2D:
			jugador_encima = body
			resbale_armado = true
			tiempo_resbale = 0.0
		return

	enemigo.set("stomped", true)

	# Mini salto en el jugador, como al pisar un Goomba.
	if body is CharacterBody2D:
		var jugador: CharacterBody2D = body
		MusicAndSounds.play_stomp_bounce()
		var maquina_jugador: Node = jugador.get_node_or_null("StateMachine")
		if maquina_jugador and maquina_jugador.has_method("change_state"):
			maquina_jugador.change_state("jumpstate")

		var fuerza: float = 320.0
		var valor_rebote: Variant = enemigo.get("stomp_bounce")
		if valor_rebote != null:
			fuerza = float(valor_rebote)
		# Se aplica después del change_state porque JumpState.enter() fija -450.
		jugador.velocity.y = -absf(fuerza)

		# Armamos el resbale desde el primer pisotón. Se ejecutará cuando el
		# jugador empiece a caer, sin depender de que salga y reentre al área.
		jugador_encima = jugador
		resbale_armado = true
		tiempo_resbale = 0.0

	var maquina: Node = enemigo.get_node_or_null("SnakeState")

	# La serpiente no muere: se aturde y vuelve a andar al terminar.
	if maquina and maquina.has_method("transition_to"):
		maquina.transition_to("SnakeStun")
	else:
		push_error("Snake: no se encontró SnakeState para el golpe.")


func _on_area_2d_body_exited(body) -> void:
	if body == jugador_encima:
		jugador_encima = null
		resbale_armado = false


func _physics_process(delta: float) -> void:
	if not resbale_armado or not is_instance_valid(jugador_encima):
		return

	# Esperar a que pase el ápice del mini salto; mientras sube no resbalamos.
	if jugador_encima.velocity.y < 0.0:
		return

	tiempo_resbale += delta
	if tiempo_resbale >= RESBALE_MAXIMO:
		resbale_armado = false
		jugador_encima = null
		return

	# El lado se decide por dónde cayó el jugador sobre el cuerpo. Usamos
	# move_and_collide porque los estados del jugador sobrescriben velocity.x.
	var enemigo: Node2D = get_parent() as Node2D
	var diferencia: float = jugador_encima.global_position.x - enemigo.global_position.x
	var lado: float = 1.0 if diferencia >= 0.0 else -1.0
	jugador_encima.move_and_collide(
		Vector2(lado * slide_speed * delta, 0.0)
	)
