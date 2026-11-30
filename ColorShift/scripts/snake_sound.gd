extends AudioStreamPlayer2D

# Tiempo entre rugidos mientras la serpiente esté en pantalla.
@export var intervalo: float = 5.0

var temporizador: float = 0.0


func _process(delta: float) -> void:
	var camara := get_viewport().get_camera_2d()

	# Fuera de la habitación visible: no suena y el contador vuelve a cero.
	if camara == null or not camara.has_method("room_at") \
			or camara.room_at(global_position) != camara.current_room:
		temporizador = 0.0
		if playing:
			stop()
		return

	temporizador += delta

	if temporizador >= intervalo:
		temporizador = 0.0
		play()
