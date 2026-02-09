extends LimboState

var player: Player

func _setup() -> void:
	player = agent as Player 
	
func _enter() -> void:
	perform_jump()
	player.stop_jump_timer()

func _update(delta: float) -> void:
	player.apply_gravity(Vector2(0, player.UP_GRAVITY), delta)
	player.apply_movement(delta)
	#if player.jump_request_timer.time_left > 0 and player.jump_count < player.MAX_JUMP_COUNT:
	if player.check_jump_event():
		perform_jump()
	#if player.is_on_wall():
	#if player.is_on_wall() and player.wall_collide_checker.is_colliding():
	if player.is_gliding:
		get_root().dispatch("to_glide")
	elif player.wall_collide_checker.is_colliding():
		get_root().dispatch("to_wall_slide")
	elif player.velocity.y >= 0:
		get_root().dispatch("to_fall")

func perform_jump():
	if player.is_on_floor() or player.coyote_timer.time_left > 0:
		player.jump_count = 1 
	else:
		player.jump_count += 1 
	player.velocity.y = player.JUMP_VELOCITY
