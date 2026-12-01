
extends Node2D

@export var effect_duration: float = 1.0

var next_color := "" # Color anunciado por el jefe; vacío = al azar

@onready var sprite := get_node_or_null("Sprite2D") as Sprite2D


func _ready() -> void:
	_sweep_to_next_color()

	if sprite == null:
		await get_tree().create_timer(effect_duration).timeout
		queue_free()
		return

	# Pop in, hold for a moment, then fade out instead of leaving a stray
	# spell sprite on screen when the colour changes.
	sprite.scale = Vector2.ZERO
	sprite.modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property(
		sprite, "scale", Vector2.ONE, effect_duration * 0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(
		sprite, "modulate:a", 1.0, effect_duration * 0.25
	)
	tween.tween_interval(effect_duration * 0.25)
	tween.tween_property(
		sprite, "modulate:a", 0.0, effect_duration * 0.25
	)

	await tween.finished

	queue_free()


# Mismo barrido que al cambiar Larry de color, en vez de cambiarlo de golpe
func _sweep_to_next_color() -> void:
	while ScreenTransition.is_busy():
		await ScreenTransition.sweep_finished
	ScreenTransition.sweep(GameManager.randomize_color.bind(next_color))
