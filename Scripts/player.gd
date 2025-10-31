extends CharacterBody3D

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var animation_player: AnimationPlayer = $hero_male/AnimationPlayer
@onready var camera: Camera3D = $SpringArm3D/Camera3D
var prev_lean := 0.0 # used to lerp with player lean angle, smoothing out lean animation
var prev_is_on_floor : bool = true
var landing : bool = false

const SPEED = 5.0
const JUMP_VELOCITY = 8

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (camera.global_basis * Vector3(input_dir.x, 0, input_dir.y))
	direction = Vector3(direction.x, 0, direction.z).normalized() * input_dir.length()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()
	
	# Handle turn
	turn_to(direction)
	
	# Animate movement
	var current_speed := velocity.length()
	const RUN_SPEED := 3.5
	const BLEND_SPEED := 0.2

	if is_on_floor():
		# Running
		if current_speed > RUN_SPEED:
			animation_tree.set("parameters/movement/transition_request", "run")
			var lean := direction.dot(global_basis.x)
			lean = lerpf(prev_lean, lean, 0.3)
			animation_tree.set("parameters/run_lean/add_amount", lean)
			prev_lean = lean
		# Walking
		elif current_speed > 0.1:
			animation_tree.set("parameters/movement/transition_request", "walk")
			var walk_speed := lerpf(0.5, 1.75, current_speed / RUN_SPEED)
			animation_tree.set("parameters/walk_speed/scale", walk_speed)
		# Idle
		else:
			animation_tree.set("parameters/movement/transition_request", "idle")
	else:
		# Falling
		if velocity.y < 0:
			animation_tree.set("parameters/movement/transition_request", "fall")
		# Jumping
		if velocity.y > 0:
			animation_tree.set("parameters/movement/transition_request", "jump")
	
	if is_on_floor() and not prev_is_on_floor:
		# Landing
		$AnimationTree.set("parameters/LandOneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
			
	prev_is_on_floor = is_on_floor()

func turn_to(direction: Vector3) -> void:
	if (direction):
		var yaw := atan2(-direction.x, -direction.z)
		yaw = lerp_angle(rotation.y, yaw, 0.3)
		rotation.y = yaw
