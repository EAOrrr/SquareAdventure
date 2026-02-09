extends LimboState

var player: Player

func _setup() -> void:
	player = agent as Player 
	
func _enter() -> void:
	perform_wall_jump()
	player.stop_jump_timer()

func _update(delta: float) -> void:
	player.apply_gravity(Vector2(0, player.UP_GRAVITY), delta)
	player.apply_movement(delta)
	#if player.jump_request_timer.time_left > 0 and player.jump_count < player.MAX_JUMP_COUNT:
	if player.check_jump_event():
		get_root().dispatch("to_jump")
	elif player.wall_collide_checker.is_colliding():
		get_root().dispatch("to_wall_slide")
	elif player.velocity.y >= 0:
		get_root().dispatch("to_fall")

func perform_wall_jump():
	var wall_normal = player.get_wall_normal()
	player.velocity.y = player.JUMP_VELOCITY
	player.velocity.x = 1000 * wall_normal.x
	if player.coyote_timer.time_left > 0:
		player.jump_count = 1
	else:
		player.jump_count += 1
