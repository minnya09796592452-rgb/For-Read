// Exact 1:1 Port of Stranded Deep 'Beam Team/Post Effects/Atmospheric Fog' (PathID=3078, SHA=b3e9b5a0f65e2ded)
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D _SkyMap : source_color, filter_linear, repeat_disable;

uniform float _StartDistance = 0.005; // 1.0 / 200.0
uniform float _Height = 0.0125;       // 1.0 / 80.0
uniform vec3 _SunPosition = vec3(0.0, 1000.0, 0.0);
uniform float _ShootLightIntensity = 0.0;

void vertex() {
POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
vec3 scene_col = texture(screen_tex, SCREEN_UV).xyz;
float raw_depth = texture(depth_tex, SCREEN_UV).r;

vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw_depth);
vec4 view_pos = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
view_pos.xyz /= view_pos.w;
float linear_depth = -view_pos.z;
vec3 world_ray = (INV_VIEW_MATRIX * vec4(view_pos.xyz, 0.0)).xyz;
vec3 world_pos = CAMERA_POSITION_WORLD + world_ray;

float u_xlat0 = linear_depth * _StartDistance;
u_xlat0 = u_xlat0 * (-1.44269502);
u_xlat0 = exp2(u_xlat0);
float dist_atten = (-u_xlat0) + 1.0;
dist_atten = dist_atten * dist_atten;

float world_y = world_ray.y + CAMERA_POSITION_WORLD.y;
vec3 ray_dir = normalize(world_ray);

float h_term = world_y * _Height;
h_term = max(h_term, 0.0);
h_term = exp2(-h_term);
float fog_alpha = min(h_term * dist_atten, 1.0);

float u_xlat12 = abs(ray_dir.y) + 1.0;
vec2 horiz_xz = ray_dir.xz / vec2(u_xlat12);
bool u_xlatb1 = (ray_dir.y < 0.0);
vec2 sky_dir_xz = u_xlatb1 ? horiz_xz : ray_dir.xz;
vec2 sky_uv = sky_dir_xz * vec2(0.100000001, 0.453999996) + vec2(0.5, 0.5);
vec3 sky_col = texture(_SkyMap, sky_uv).xyz;

float dist_to_sun = length(_SunPosition - world_pos);
float light_falloff = clamp(dist_to_sun * 0.0350000001, 0.0, 1.0);
vec3 fog_tinted = (-sky_col) * vec3(0.0, 0.0, 0.00100000005) + vec3(1.0, 1.0, 1.05);
fog_tinted = fog_tinted * sky_col + vec3(1.0, 1.0, 1.0);
fog_tinted = fog_tinted - sky_col;
vec3 lightning_col = vec3(_ShootLightIntensity) * fog_tinted + sky_col;
vec3 final_fog_col = vec3(light_falloff) * (sky_col - lightning_col) + lightning_col;

ALBEDO = vec3(fog_alpha) * (final_fog_col - scene_col) + scene_col;
ALPHA = 1.0;
}
