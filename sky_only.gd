extends Node3D

# Sky, sun, and procedural cloud integration.

@export_group("Sky")
@export var sky_radius: float = 1400.0

@export_group("Atmosphere Colors")
@export var horizon_color: Color = Color(0.52, 0.66, 0.86, 1.0)
@export var zenith_color: Color = Color(0.08, 0.22, 0.48, 1.0)

@export_group("Sun Connection")
@export var sun_color: Color = Color(1.0, 0.9922, 0.9853, 1.0)

@export_group("Clouds")
@export var clouds_enabled: bool = true
@export_range(0.0, 1.0, 0.01) var cloud_opacity: float = 1.0
@export var cloud_radius: float = 1390.0

@onready var sun: DirectionalLight3D = $Sun
@onready var sky_dome: MeshInstance3D = $SkyDome

var sky_material: ShaderMaterial
var cloud_material: ShaderMaterial


func _ready() -> void:
	setup_sky()
	setup_clouds()
	update_sun_connection()


func setup_sky() -> void:
	sky_material = sky_dome.material_override as ShaderMaterial

	if sky_material == null:
		push_error("Sky: SkyDome ShaderMaterial is missing.")
		return

	sky_material.set_shader_parameter("horizon_color", horizon_color)
	sky_material.set_shader_parameter("zenith_color", zenith_color)
	sky_material.set_shader_parameter("sun_color", sun_color)


func setup_clouds() -> void:
	if not clouds_enabled:
		return

	var cloud_shader := load(
		"res://NYAMIST_Exact_Shaders/clouds_165_exact.gdshader"
	) as Shader

	if cloud_shader == null:
		push_error("Sky: Exact cloud shader is missing.")
		return

	cloud_material = ShaderMaterial.new()
	cloud_material.shader = cloud_shader
	cloud_material.render_priority = 1
	cloud_material.set_shader_parameter(
		"_AltoCumulusCloudLayer",
		_create_cloud_texture(165, 0.018)
	)
	cloud_material.set_shader_parameter(
		"_CirrusCloudLayer",
		_create_cloud_texture(3110, 0.032)
	)
	cloud_material.set_shader_parameter("_StormFade", 0.0)

	var cloud_mesh := SphereMesh.new()
	cloud_mesh.radius = cloud_radius
	cloud_mesh.height = cloud_radius * 2.0
	cloud_mesh.radial_segments = 64
	cloud_mesh.rings = 32

	var cloud_dome := MeshInstance3D.new()
	cloud_dome.name = "CloudDome"
	cloud_dome.mesh = cloud_mesh
	cloud_dome.material_override = cloud_material
	cloud_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud_dome)


func _create_cloud_texture(seed_base: int, frequency: float) -> ImageTexture:
	var channels: Array[FastNoiseLite] = []

	for channel_index in range(4):
		var noise := FastNoiseLite.new()
		noise.seed = seed_base + channel_index * 97
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		noise.frequency = frequency
		noise.fractal_octaves = 4
		noise.fractal_gain = 0.5
		channels.append(noise)

	var image := Image.create(256, 256, false, Image.FORMAT_RGBA8)

	for y in range(256):
		for x in range(256):
			var px := float(x)
			var py := float(y)
			var pixel := Color(
				(channels[0].get_noise_2d(px, py) + 1.0) * 0.5,
				(channels[1].get_noise_2d(px, py) + 1.0) * 0.5,
				(channels[2].get_noise_2d(px, py) + 1.0) * 0.5,
				(channels[3].get_noise_2d(px, py) + 1.0) * 0.5
			)
			image.set_pixel(x, y, pixel)

	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func update_sun_connection() -> void:
	if sun == null:
		return

	var sun_direction: Vector3 = sun.global_basis.z.normalized()

	if sky_material != null:
		sky_material.set_shader_parameter("sun_direction", sun_direction)
		sky_material.set_shader_parameter("sun_color", sun.light_color)

	if cloud_material != null:
		cloud_material.set_shader_parameter("_SunDirection", sun_direction)
		cloud_material.set_shader_parameter("_SunColor", sun.light_color)
		cloud_material.set_shader_parameter("_AltoCumulusIntensity", cloud_opacity)
		cloud_material.set_shader_parameter("_CirrusCloudDensity", 0.1 * cloud_opacity)


func _process(_delta: float) -> void:
	update_sun_connection()
