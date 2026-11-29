extends Node2D

@export var hitzone: Area2D
@export var margen_pison: float = 20.0

@onready var state_machine: StateMachine = get_node("../../Player/StateMachine")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	# El pisotón ya puso esta bandera antes de que se emitiera esta señal.
	var rana: Node = get_parent()
	if rana.get("siendo_pisado") == true:
		return

	# Si el jugador viene de arriba, es un pisotón: la rana muere, no él.
	# Se mide desde el centro del hitbox del jugador para no depender del
	# orden en que se emitan las señales de las dos áreas.
	var y_jugador: float = body.global_position.y
	var hitbox := body.get_node_or_null("PlayerHitbox") as CollisionShape2D
	if hitbox:
		y_jugador = hitbox.global_position.y

	if y_jugador < global_position.y - margen_pison:
		return

	if hitzone and hitzone.get_overlapping_bodies().has(body):
		return

	state_machine.change_state("deathstate")
