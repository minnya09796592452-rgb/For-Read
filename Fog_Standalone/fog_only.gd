extends Node3D
class_name FogOnly

@export var camera_path: NodePath
@export var sun_path: NodePath
@export var sky_dome_path: NodePath

@export_group("Atmospheric Fog")
@export_range(1.0, 2000.0, 1.0) var fog_height: float = 80.0
@export_range(1.0, 5000.0, 1.0) var start_distance: float = 200.0
@export_range(0.0, 10.0, 0.01) var shoot_light_intensity: float = 0.0

var fog_material: ShaderMaterial
var sky_map: ImageTexture
var camera: Camera3D
var sun: DirectionalLight3D
var sky_dome: MeshInstance3D


func _ready() -> void:
	camera = get_node_or_null(camera_path) as Camera3D
	sun = get_node_or_null(sun_path) as DirectionalLight3D
	sky_dome = get_node_or_null(sky_dome_path) as MeshInstance3D

	if camera == null:
		push_error("FogOnly: Camera3D reference missing.")
		return

	if sun == null:
		push_error("FogOnly: Sun reference missing.")
		return

	if sky_dome == null:
		push_error("FogOnly: SkyDome reference missing.")
		return

	_create_sky_map()
	_create_fog()


func _create_sky_map() -> void:
	var image := Image.create(256, 128, false, Image.FORMAT_RGBA8)

	var material := sky_dome.material_override as ShaderMaterial
	var horizon := Color(0.52, 0.66, 0.86, 1.0)
	var zenith := Color(0.08, 0.22, 0.48, 1.0)

	if material != null:
		var h = material.get_shader_parameter("horizon_color")
		var z = material.get_shader_parameter("zenith_color")

		if h is Color:
			horizon = h
		if z is Color:
			zenith = z

	for y in range(128):
		var t := float(y) / 127.0
		var factor := smoothstep(0.0, 1.0, t)
		var color := horizon.lerp(zenith, factor)

		for x in range(256):
			image.set_pixel(x, y, color)

	sky_map = ImageTexture.create_from_image(image)


func _create_fog() -> void:
	var shader := load("res://Fog_Standalone/fog_only.gdshader") as Shader

	if shader == null:
		push_error("FogOnly: Atmospheric shader missing.")
		return

	fog_material = ShaderMaterial.new()
	fog_material.shader = shader
	fog_material.render_priority = 127

	fog_material.set_shader_parameter(
		"_StartDistance",
		1.0 / maxf(start_distance, 0.001)
	)
	fog_material.set_shader_parameter(
		"_Height",
		1.0 / maxf(fog_height, 0.001)
	)
	fog_material.set_shader_parameter("_SkyMap", sky_map)

	var quad := MeshInstance3D.new()
	quad.name = "AtmosphericFog"

	var mesh := QuadMesh.new()
	mesh.size = Vector2(2.0, 2.0)

	quad.mesh = mesh
	quad.material_override = fog_material
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	camera.add_child(quad)
	_update_sun_connection()


func _process(_delta: float) -> void:
	_update_sun_connection()


func _update_sun_connection() -> void:
	if fog_material == null or sun == null:
		return

	# Use the direction from the scene toward the sun source.
	var sun_direction := -sun.global_basis.z.normalized()
	var sun_world_position := sun.global_position + sun_direction * 1000.0

	fog_material.set_shader_parameter("_SunPosition", sun_world_position)
	fog_material.set_shader_parameter(
		"_ShootLightIntensity",
		shoot_light_intensity
	)


func update_fog(height: float, distance: float) -> void:
	fog_height = maxf(height, 0.001)
	start_distance = maxf(distance, 0.001)

	if fog_material == null:
		return

	fog_material.set_shader_parameter("_Height", 1.0 / fog_height)
	fog_material.set_shader_parameter(
		"_StartDistance",
		1.0 / start_distance
	)
