extends CharacterBody2D


var SPEED = 80.0
const JUMP_VELOCITY = -250.0
const COYOTE_TIME=0.1
var coyote_timer=0.0
const JUMP_BUFFER_TIME=0.1
var jump_buffer_timer=0.0
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	# update coyote timer
	if is_on_floor():
		coyote_timer=COYOTE_TIME
	else:
		coyote_timer-=delta
		# add gravity
		velocity += get_gravity() * delta

	# update jump buffer
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer=JUMP_BUFFER_TIME
	else:
		jump_buffer_timer-=delta
		
	# handle jump
	if jump_buffer_timer>0 and coyote_timer >0:
		velocity.y = JUMP_VELOCITY
		coyote_timer=0.0
		jump_buffer_timer=0.0

	# input direction:-1,0,1
	var direction := Input.get_axis("move_left", "move_right")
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
