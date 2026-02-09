extends LimboState

var player: Player

func _setup() -> void:
	player = agent as Player 

func _enter() -> void:
	player.velocity.y = 100

func _update(delta: float) -> void:
	player.apply_gravity(Vector2(0, player.GLIDE_GRAVITY), delta)
	player.velocity.y = min(player.velocity.y, player.GLIDE_MAX_SPEED)
	player.apply_movement(delta)
	
	if player.check_jump_event():
		get_root().dispatch("to_jump")
	elif player.is_on_floor():
			if is_zero_approx(player.direction):
				get_root().dispatch("to_idle")
			else:
				get_root().dispatch("to_move")
	elif not player.is_gliding:
		if player.wall_collide_checker.is_colliding():
			get_root().dispatch("to_wall_slide")
		else:
			get_root().dispatch("to_fall")
