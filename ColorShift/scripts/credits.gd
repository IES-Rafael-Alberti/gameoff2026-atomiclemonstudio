extends Control

func _ready() -> void:
	$CreditsTimer.start()


func _on_credits_timer_timeout() -> void:
	SceneManager.change_scene("main_menu") # quit() dejaba la web en negro
