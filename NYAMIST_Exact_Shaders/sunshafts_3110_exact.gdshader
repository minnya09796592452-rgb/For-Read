// Exact 1:1 Port of Stranded Deep 'Beam Team/Post Effects/Sunshafts' (PathID=3110, SHA=c87bb1f4184aaab8)
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never;

uniform sampler2D _MainTex : hint_screen_texture, filter_linear;
uniform sampler2D _CameraDepthTexture : hint_depth_texture, filter_nearest;
uniform vec4 _SunColor : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform vec4 _SunPosition = vec4(0.5, 0.5, 0.0, 1.0);
uniform vec4 _SunThreshold = vec4(0.87, 0.74, 0.65, 1.0);
uniform vec4 _BlurRadius4 = vec4(0.005, 0.005, 0.0, 0.0);

void vertex() {
POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
vec3 base_col = texture(_MainTex, SCREEN_UV).rgb;
vec2 dir = (_SunPosition.xy - SCREEN_UV) * _BlurRadius4.xy;
vec2 uv = SCREEN_UV;
vec3 accum = vec3(0.0);
for (int i = 0; i < 6; i++) {
uv += dir;
float d = texture(_CameraDepthTexture, uv).r;
vec3 s = max(texture(_MainTex, uv).rgb - _SunThreshold.rgb, vec3(0.0));
float sky_mask = step(0.99000001, d);
accum += s * sky_mask;
}
vec3 shafts = accum * 0.166666672 * _SunColor.rgb;
ALBEDO = base_col + shafts;
ALPHA = 1.0;
}
