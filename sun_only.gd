extends DirectionalLight3D

# Unity Sun Light - PathID 285

@export_group("Unity Sun Light 285")
@export var sun_intensity: float = 1.0
@export var sun_color: Color = Color(1.0, 0.9922, 0.9853, 1.0)
@export var sun_rotation: Vector3 = Vector3(21.56, 0.0, 0.0)
@export var sun_shadows: bool = true

@export_group("Sun Disc Mesh")
@export var disc_radius: float = 0.7
@export var disc_distance: float = 80.0

var sun_disc: MeshInstance3D


func _ready() -> void:
	apply_sun()
	create_sun_disc()


func apply_sun() -> void:
	rotation_degrees = sun_rotation
	light_color = sun_color
	light_energy = sun_intensity
	shadow_enabled = sun_shadows


func create_sun_disc() -> void:
	sun_disc = MeshInstance3D.new()
	sun_disc.name = "SunDisc"
	add_child(sun_disc)

	var sphere := SphereMesh.new()
	sphere.radius = disc_radius
	sphere.height = disc_radius * 2.0
	sphere.radial_segments = 32
	sphere.rings = 16

	sun_disc.mesh = sphere
	sun_disc.position = Vector3(0.0, 0.0, -disc_distance)

	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = sun_color
	material.emission_enabled = true
	material.emission = sun_color
	material.emission_energy_multiplier = 2.0
	material.no_depth_test = true

	sun_disc.material_override = material
