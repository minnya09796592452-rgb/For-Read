// Exact 1:1 Port of Stranded Deep 'Beam Team/Post Effects/UnderWater' (PathID=3077, SHA=f48468be7b82f5ae)
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never;

uniform sampler2D _MainTex : hint_screen_texture, filter_linear;
uniform sampler2D _CameraDepthTexture : hint_depth_texture, filter_nearest;
uniform vec4 _Beam_UnderwaterColor : source_color = vec4(0.0500000119, 0.25999999, 0.350000024, 1.0);
uniform vec4 _Beam_UnderwaterInscatterColor : source_color = vec4(0.300000012, 0.699999988, 0.899999976, 1.0);
uniform float _BelowVisibility = 35.0;
uniform float _StormFade = 0.0;
uniform vec3 Ceto_SunDir = vec3(0.0, 1.0, 0.0);

void vertex() {
POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
vec3 scene_col = texture(_MainTex, SCREEN_UV).rgb;
float raw_depth = texture(_CameraDepthTexture, SCREEN_UV).r;
vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw_depth);
vec4 view_pos = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
view_pos.xyz /= view_pos.w;
float dist = -view_pos.z;
vec3 ray_dir = normalize((INV_VIEW_MATRIX * vec4(view_pos.xyz, 0.0)).xyz);

float fog_factor = clamp(1.0 - exp(-dist / max(_BelowVisibility, 0.001)), 0.0, 1.0);
float sun_scatter = pow(max(dot(ray_dir, normalize(Ceto_SunDir)), 0.0), 4.0) * (1.0 - _StormFade);
vec3 uw_col = mix(_Beam_UnderwaterColor.rgb, _Beam_UnderwaterInscatterColor.rgb, sun_scatter * 0.5);

ALBEDO = mix(scene_col, uw_col, fog_factor);
ALPHA = 1.0;
}
