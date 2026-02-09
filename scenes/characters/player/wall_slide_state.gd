extends LimboState

var player: Player

func _setup() -> void:
	player = agent as Player 
	
func _enter() -> void:
	player.jump_count = 0

func _update(delta: float) -> void:
	player.apply_gravity(Vector2(0, player.UP_GRAVITY), delta)
	player.apply_movement(delta)
	if player.check_jump_event():
		get_root().dispatch("to_wall_jump")
	elif player.is_on_floor():
		if is_zero_approx(player.direction):
			get_root().dispatch("to_idle")
		else:
			get_root().dispatch("to_move")
	elif not player.wall_collide_checker.is_colliding():
		player.enter_jumpable_to_fall()
		get_root().dispatch("to_fall")
