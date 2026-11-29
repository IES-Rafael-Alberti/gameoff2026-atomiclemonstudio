extends Node
class_name SnakeState

signal Transitioned(snakestate, new_snakestate_name)

# Player centres this close vertically are treated as being on the same floor.
const SAME_LEVEL_TOLERANCE := 32.0

@export var snake: CharacterBody2D
@export var sprite: AnimatedSprite2D


func enter():
	pass


func exit():
	pass


func update(_delta: float):
	pass


func physics_update(_delta: float):
	pass


func play_animation(animation_name: String):
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(animation_name):
		sprite.play(animation_name)


func apply_gravity(delta: float):
	if snake and not snake.is_on_floor():
		var gravity: float = ProjectSettings.get_setting(
			"physics/2d/default_gravity"
		)
		snake.velocity.y += gravity * delta
