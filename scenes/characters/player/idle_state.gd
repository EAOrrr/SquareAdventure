extends LimboState

var player: Player

func _setup() -> void:
	player = agent as Player 

func _enter() -> void:
	player.jump_count = 0

func _update(delta: float) -> void:
	print("should jump: ", player.check_jump_event())
	if player.check_jump_event():
		get_root().dispatch("to_jump")
		print("dispatch to_jump")
	elif !player.is_on_floor():
		get_root().dispatch("to_fall")
		player.enter_jumpable_to_fall()
	elif !is_zero_approx(player.direction):
		get_root().dispatch(EVENT_FINISHED)
		
	
