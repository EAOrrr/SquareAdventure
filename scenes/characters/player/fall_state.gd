extends LimboState

var player: Player

func _setup() -> void:
	player = agent as Player 

func _update(delta: float) -> void:
	player.apply_gravity(Vector2(0, player.DOWN_GRAVITY), delta)
	player.apply_movement(delta)
	if player.check_jump_event():
		get_root().dispatch("to_jump")
	elif player.is_gliding:
		get_root().dispatch("to_glide")
	elif player.wall_collide_checker.is_colliding():
		get_root().dispatch("to_wall_slide")
	elif player.is_on_floor():
		if is_zero_approx(player.direction):
			get_root().dispatch("to_idle")
		else:
			get_root().dispatch("to_move")
