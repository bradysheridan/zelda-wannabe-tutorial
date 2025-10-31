extends SpringArm3D

@onready var player: CharacterBody3D = get_parent()
@onready var camera: Camera3D = $Camera3D
@export var turn_rate := 120
var mouse_input: Vector2 = Vector2()
var mouse_sensitivity := 0.1;
var camera_height := 1.365

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spring_length = camera.position.z
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var look_input := Input.get_vector("view_right", "view_left", "view_down", "view_up")
	look_input = look_input * turn_rate * delta
	look_input += mouse_input
	mouse_input = Vector2()
	rotation_degrees.x += look_input.y
	rotation_degrees.y += look_input.x
	rotation_degrees.x = clampf(rotation_degrees.x, -70, 50)
	
func _input(event: InputEvent) -> void:
	# On mouse move, set mouse_input to mouse's relative position to be processed by _process
	if event is InputEventMouseMotion:
		mouse_input = -event.relative * mouse_sensitivity
		return
	
	# On escape press, change mouse mode to visible
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	
	# On left click, change mouse mode to captured
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return

func _physics_process(delta: float) -> void:
	position = player.position + Vector3(0, camera_height, 0)
