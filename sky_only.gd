extends Node3D

# SKY - Sun connection

@export_group("Sky")
@export var sky_radius: float = 1400.0

@export_group("Atmosphere Colors")
@export var horizon_color: Color = Color(0.52, 0.66, 0.86, 1.0)
@export var zenith_color: Color = Color(0.08, 0.22, 0.48, 1.0)

@export_group("Sun Connection")
@export var sun_color: Color = Color(1.0, 0.9922, 0.9853, 1.0)

@onready var sun: DirectionalLight3D = $Sun
@onready var sky_dome: MeshInstance3D = $SkyDome

var sky_material: ShaderMaterial


func _ready() -> void:
	setup_sky()
	update_sun_connection()


func setup_sky() -> void:
	sky_material = sky_dome.material_override as ShaderMaterial

	if sky_material == null:
		push_error("Sky ShaderMaterial is missing.")
		return

	sky_material.set_shader_parameter("horizon_color", horizon_color)
	sky_material.set_shader_parameter("zenith_color", zenith_color)
	sky_material.set_shader_parameter("sun_color", sun_color)


func update_sun_connection() -> void:
	if sun == null or sky_material == null:
		return

	var sun_direction: Vector3 = sun.global_basis.z.normalized()

	sky_material.set_shader_parameter(
		"sun_direction",
		sun_direction
	)

	sky_material.set_shader_parameter(
		"sun_color",
		sun.light_color
	)


func _process(_delta: float) -> void:
	update_sun_connection()
