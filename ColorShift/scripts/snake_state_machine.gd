extends SnakeState

@export var initial_snakestate: SnakeState

var current_snakestate: SnakeState
var snakestates: Dictionary = {}


func _ready():
	print("===== SNAKE FSM INITIALIZING =====")

	for child in get_children():
		if child is SnakeState:
			var state_name = child.name.to_lower()

			snakestates[state_name] = child
			child.Transitioned.connect(on_child_transition)

			print("Estado registrado: ", state_name)

	if initial_snakestate:
		current_snakestate = initial_snakestate
		print("Estado inicial: ", current_snakestate.name)
		current_snakestate.enter()
	else:
		push_error("No has asignado Initial Snakestate")


func _process(delta):
	if current_snakestate:
		current_snakestate.update(delta)


func _physics_process(delta):
	if current_snakestate:
		current_snakestate.physics_update(delta)


func on_child_transition(snakestate, new_snakestate_name):
	if snakestate != current_snakestate:
		return

	transition_to(new_snakestate_name)


func transition_to(new_snakestate_name: String):
	if not current_snakestate:
		return

	# Mientras está aturdida solo puede volver a andar al terminar el golpe.
	if current_snakestate.name == "SnakeStun" and \
			new_snakestate_name.to_lower() != "snakewalk":
		return

	var target_name = new_snakestate_name.to_lower()

	var new_snakestate = snakestates.get(target_name)

	if not new_snakestate:
		push_error("FSM: No existe el estado " + target_name)
		return

	if new_snakestate == current_snakestate:
		return

	print("FSM: CAMBIANDO ", current_snakestate.name, " -> ", new_snakestate.name)

	current_snakestate.exit()
	current_snakestate = new_snakestate
	current_snakestate.enter()
