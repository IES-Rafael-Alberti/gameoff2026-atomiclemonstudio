extends Node2D
## Level 7 starts with the second color wheel already unlocked. It was
## obtained in level 4 and stays available for the rest of the game.
##
## _enter_tree() runs on the parent before the children enter the tree, so the
## wheel is active before tile_map_manager.gd reads the initial color.

@export var cooldown_drop_per_hit: float = 2.0 # Segundos que pierde el botón por golpe

@onready var _button := $Button
@onready var _boss := $BeChamel
@onready var _start_cooldown: float = _button.cooldown


func _enter_tree() -> void:
	if not GameManager.has_second_wheel:
		GameManager.obtain_second_wheel()


func _ready() -> void:
	_boss.health_changed.connect(_on_boss_hit)


func _on_boss_hit(health: int) -> void:
	var hits: int = _boss.max_health - health
	_button.cooldown = maxf(_start_cooldown - cooldown_drop_per_hit * hits, 0.0)
