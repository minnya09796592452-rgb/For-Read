extends Node

@export var camera_path: NodePath = NodePath("../Camera3D")
@export var joystick_path: NodePath = NodePath("../TouchLookController/TouchLookJoystick")
@export var look_sensitivity: float = 2.0
@export var pitch_limit: float = 85.0
@export var invert_y: bool = false

var camera: Camera3D
var joystick: Node
var yaw: float
var pitch: float

func _ready() -> void:
	camera = get_node_or_null(camera_path) as Camera3D
	joystick = get_node_or_null(joystick_path)
	if camera == null:
		push_error("CameraController: Camera3D missing.")
		return
	yaw = camera.rotation.y
	pitch = camera.rotation.x

func _process(delta: float) -> void:
	if camera == null:
		return
	var look := Vector2(
		Input.get_joy_axis(0, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	)
	if joystick != null and joystick.has_method("get_look_vector"):
		look += joystick.call("get_look_vector")
	if absf(look.x) < 0.15:
		look.x = 0.0
	if absf(look.y) < 0.15:
		look.y = 0.0
	yaw -= look.x * look_sensitivity * delta * 60.0
	var vertical := -look.y if invert_y else look.y
	pitch -= vertical * look_sensitivity * delta * 60.0
	pitch = clampf(pitch, deg_to_rad(-pitch_limit), deg_to_rad(pitch_limit))
	camera.rotation = Vector3(pitch, yaw, 0.0)
