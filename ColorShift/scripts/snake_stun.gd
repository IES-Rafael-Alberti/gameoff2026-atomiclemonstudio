extends SnakeState
class_name SnakeStun

# Tiempo que la serpiente se queda aturdida tras el pisotón.
@export var duration: float = 3.0

# Si la animación "hit" se editara y la señal no llegara, seguimos avanzando.
const HIT_FALLBACK_SECONDS := 1.0

var tiempo_transcurrido: float = 0.0
var tiempo_hit: float = 0.0
var hit_en_curso: bool = false
var senal_conectada: bool = false


func enter():
	if snake:
		snake.velocity = Vector2.ZERO
		snake.set("stomped", true)

	tiempo_transcurrido = 0.0
	tiempo_hit = 0.0
	hit_en_curso = true

	# Primero el golpe; el aturdimiento empieza cuando termina esa animación.
	if sprite and not sprite.animation_finished.is_connected(_on_animation_finished):
		sprite.animation_finished.connect(_on_animation_finished)
		senal_conectada = true

	play_animation("hit")


func exit():
	_desconectar_hit()
	hit_en_curso = false


func update(_delta):
	pass


func physics_update(delta):
	if not snake:
		return

	# Aturdida: sin movimiento horizontal, pero con gravedad para no flotar.
	snake.velocity.x = 0.0
	apply_gravity(delta)
	snake.move_and_slide()

	if hit_en_curso:
		tiempo_hit += delta
		# La señal suele llegar primero; esto evita quedarse atrapada en "hit".
		if tiempo_hit >= HIT_FALLBACK_SECONDS:
			_empezar_stun()
		return

	tiempo_transcurrido += delta

	if tiempo_transcurrido >= duration:
		snake.set("stomped", false)
		Transitioned.emit(self, "SnakeWalk")


func _on_animation_finished() -> void:
	# Godot 4 emite esta señal sin argumentos; la conexión solo está activa
	# mientras se reproduce "hit".
	if hit_en_curso and sprite and sprite.animation == &"hit":
		_empezar_stun()


func _empezar_stun() -> void:
	if not hit_en_curso:
		return

	hit_en_curso = false
	_desconectar_hit()

	tiempo_transcurrido = 0.0
	play_animation("stun")


func _desconectar_hit() -> void:
	if sprite and senal_conectada and sprite.animation_finished.is_connected(_on_animation_finished):
		sprite.animation_finished.disconnect(_on_animation_finished)
	senal_conectada = false
