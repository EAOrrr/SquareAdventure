extends CharacterBody2D
class_name Player

@onready var jump_request_timer: Timer = $JumpRequestTimer
@onready var coyote_timer: Timer = $CoyoteTimer

@onready var limbo_hsm: LimboHSM = $LimboHSM
@onready var idle_state: LimboState = $LimboHSM/IdleState
@onready var move_state: LimboState = $LimboHSM/MoveState
@onready var jump_state: LimboState = $LimboHSM/JumpState
@onready var fall_state: LimboState = $LimboHSM/FallState
@onready var wall_slide_state: LimboState = $LimboHSM/WallSlideState
@onready var wall_jump_state: LimboState = $LimboHSM/WallJumpState
@onready var glide_state: LimboState = $LimboHSM/GlideState

@onready var root: Node2D = $Root
@onready var wall_collide_checker: RayCast2D = $Root/RayCast2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const UP_GRAVITY = 1000
const DOWN_GRAVITY = 2000
const GLIDE_GRAVITY = 200
const MAX_JUMP_COUNT: int = 1
const GLIDE_MAX_SPEED = 300 

var was_on_floor: bool
var direction: float
var is_gliding: bool
var jump_count: int = 0

func _ready() -> void:
	_init_state_machine()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		jump_request_timer.start()

func _init_state_machine() -> void:
	# move and idle
	limbo_hsm.add_transition(idle_state, move_state, idle_state.EVENT_FINISHED)
	limbo_hsm.add_transition(move_state, idle_state, move_state.EVENT_FINISHED)
	# to jump state
	limbo_hsm.add_transition(idle_state, jump_state, "to_jump")
	limbo_hsm.add_transition(move_state, jump_state, "to_jump")
	limbo_hsm.add_transition(fall_state, jump_state, "to_jump")
	limbo_hsm.add_transition(wall_jump_state, jump_state, "to_jump")
	# to fall state
	limbo_hsm.add_transition(limbo_hsm.ANYSTATE, fall_state, "to_fall")
	# from fall state to ground
	limbo_hsm.add_transition(fall_state, idle_state, "to_idle")
	limbo_hsm.add_transition(fall_state, move_state, "to_move")
	# from air to wall slide state
	limbo_hsm.add_transition(jump_state, wall_slide_state, "to_wall_slide")
	limbo_hsm.add_transition(fall_state, wall_slide_state, "to_wall_slide")
	limbo_hsm.add_transition(wall_jump_state, wall_slide_state, "to_wall_slide")
	limbo_hsm.add_transition(glide_state, wall_slide_state, "to_wall_slide")
	# from wall slide state
	limbo_hsm.add_transition(wall_slide_state, wall_jump_state, "to_wall_jump")
	limbo_hsm.add_transition(wall_slide_state, idle_state, "to_idle")
	limbo_hsm.add_transition(wall_slide_state, move_state, "to_move")
	# from air to to stomp state
	pass
	# from air to glide state
	limbo_hsm.add_transition(jump_state, glide_state, "to_glide")
	limbo_hsm.add_transition(fall_state, glide_state, "to_glide")
	limbo_hsm.add_transition(wall_jump_state, glide_state, "to_glide")
	# from glide state
	limbo_hsm.add_transition(glide_state, wall_jump_state, "to_wall_jump")
	limbo_hsm.add_transition(glide_state, idle_state, "to_idle")
	limbo_hsm.add_transition(glide_state, move_state, "to_move")
	limbo_hsm.add_transition(glide_state, jump_state, "to_jump")
	
	limbo_hsm.initialize(self)
	limbo_hsm.set_active(true)

	
func _physics_process(delta: float) -> void:
	# input handling
	direction = Input.get_axis("left", "right")
	is_gliding = Input.is_action_pressed("glide")
	
	move_and_slide()
	# debug
	print("State: ", limbo_hsm.get_active_state().name)
	print("Jump count: ", jump_count)
	print("is_gliding: ", is_gliding)

func check_jump_event() -> bool:
	var can_jump = (jump_count < MAX_JUMP_COUNT) or coyote_timer.time_left > 0
	var should_jump = can_jump and jump_request_timer.time_left > 0
	return should_jump

func enter_jumpable_to_fall():
	jump_count = 1
	coyote_timer.start()
	
func stop_jump_timer():
	coyote_timer.stop()
	jump_request_timer.stop()

func apply_movement(delta: float):
	velocity.x = direction * SPEED
	face_dir(velocity.x)
	
func apply_gravity(gravity: Vector2, delta: float):
	velocity += gravity * delta

#func apply_glide(acceleration: float, max_speed: float, delta: float):
	#velocity.y += acceleration * delta
	#

func face_dir(dir: float) -> void:
	if dir > 0.0 and root.scale.x < 0.0:
		root.scale.x = 1.0;
	if dir < 0.0 and root.scale.x > 0.0:
		root.scale.x = -1.0;
