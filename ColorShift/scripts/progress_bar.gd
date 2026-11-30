
extends TextureProgressBar

@export var chameleon: CharacterBody2D

var max_health: float = 100.0
var health_tween: Tween


func _ready() -> void:
	if chameleon == null:
		push_error("HealthBar: Chameleon reference is missing!")
		return

	max_health = float(chameleon.health)

	min_value = 0.0
	max_value = max_health
	step = 1.0
	value = max_health

	chameleon.health_changed.connect(_on_health_changed)

	print("Initial value: ", value)
	print("Maximum value: ", max_value)


func _on_health_changed(new_health: int) -> void:
	# Cancel any previous animation.
	if health_tween != null and health_tween.is_running():
		health_tween.kill()

	# Clamp the new health.
	var target_health: float = clampf(
		float(new_health),
		min_value,
		max_health
	)

	# Animate towards the new health.
	health_tween = create_tween()
	health_tween.tween_property(
		self,
		"value",
		target_health,
		0.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
