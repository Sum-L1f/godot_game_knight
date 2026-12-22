extends CharacterBody2D


var SPEED = 80.0
const JUMP_VELOCITY = -250.0
const COYOTE_TIME=0.1
var coyote_timer=0.0
const JUMP_BUFFER_TIME=0.1
var jump_buffer_timer=0.0
var double_jump=false
var jumps_left=0
var unlock_running=false
var unlock_frozen=false
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: CanvasLayer = %GameManager

# connect the signal of unlocking doublejump
func _ready():
	game_manager.double_jump.connect(_play_unlock)
	
func _physics_process(delta: float) -> void:
	if unlock_frozen:
		velocity=Vector2.ZERO
		animated_sprite.play("idle")
		move_and_slide()
		return
	# update coyote timer
	if is_on_floor():
		coyote_timer=COYOTE_TIME
		#reset double jump
		if double_jump:
			jumps_left=1
	else:
		coyote_timer-=delta
		# add gravity
		velocity += get_gravity() * delta
	if not unlock_running:
	# update jump buffer
		if Input.is_action_just_pressed("jump"):
			jump_buffer_timer=JUMP_BUFFER_TIME
		else:
			jump_buffer_timer-=delta
	else:
		jump_buffer_timer=0.0	
	# handle jump
	if jump_buffer_timer>0 and not unlock_running:
		if coyote_timer >0:
			velocity.y = JUMP_VELOCITY
			coyote_timer=0.0
			jump_buffer_timer=0.0
		elif double_jump and jumps_left>0:
			velocity.y = JUMP_VELOCITY
			jumps_left-=1
			jump_buffer_timer=0.0
	# input direction:-1,0,1
	var direction=0.0
	if not unlock_running:
		direction= Input.get_axis("move_left", "move_right")
	# flip the sprite
	if direction>0:
		animated_sprite.flip_h=false
	elif direction<0:
		animated_sprite.flip_h=true
		
	# play animation
	if is_on_floor():
		if direction==0:
			animated_sprite.play("idle")
		else:
			if Input.is_action_pressed("run"):
				SPEED=130
				animated_sprite.play("run")
			else:
				SPEED=80
				animated_sprite.play("walk")
	else:
		animated_sprite.play("jump")
	
	# apply movement
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
#autoplay doublejump when unlocking
func _play_unlock():
	if unlock_running:
		return
	unlock_running=true
	double_jump=true
	jumps_left=1
	var waited=0.0
	while not is_on_floor() and waited<1.0:
		await get_tree().physics_frame
		waited+=get_physics_process_delta_time()
	unlock_frozen=true
	velocity=Vector2.ZERO
	await get_tree().create_timer(1.0).timeout
	unlock_frozen=false
	velocity.x=0.0
	velocity.y=JUMP_VELOCITY
	await get_tree().create_timer(0.32).timeout
	if not is_on_floor():
		velocity.y=JUMP_VELOCITY
		jumps_left=0
	var fall_time=0.0
	while not is_on_floor() and fall_time<3.0:
		await get_tree().physics_frame
		fall_time+=get_physics_process_delta_time()
	velocity.x=0.0	
	unlock_running=false	
		
	
	
