// Exact 1:1 Port of Stranded Deep 'Beam Team/Atmosphere/Clouds' (PathID=165, SHA=968288d20fa2af19)
shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_draw_never;

uniform sampler2D _AltoCumulusCloudLayer : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D _CirrusCloudLayer : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 _CloudColor : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 _SunColor : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform vec3 _SunDirection = vec3(0.0, 1.0, 0.0);
uniform vec3 _MoonDirection = vec3(0.0, -1.0, 0.0);
uniform vec4 _WindDirection = vec4(2.0, 1.0, 2.0, 1.0);
uniform float _AltoCumulusIntensity = 1.0;
uniform float _AltoCumulusCloudDensity = 0.800000012;
uniform float _AltoCumulusCloudShading = 0.800000012;
uniform float _AltoCumulusCloudScale1 = 5.0;
uniform float _AltoCumulusCloudScale2 = 6.0;
uniform float _AltoCumulusCloudSpeed1 = 0.15;
uniform float _AltoCumulusCloudSpeed2 = 0.25;
uniform float _CirrusCloudDensity = 0.100000001;
uniform float _CirrusCloudShading = 1.0;
uniform float _CirrusCloudScale1 = 30.0;
uniform float _CirrusCloudScale2 = 15.0;
uniform float _CirrusCloudSpeed1 = 0.15;
uniform float _CirrusCloudSpeed2 = 0.25;
uniform float _StormFade = 0.0;

void fragment() {
vec3 dir = normalize(VERTEX);
float horizon_fade = smoothstep(0.0500000007, 0.200000003, dir.y);
vec2 base_uv = dir.xz / max(dir.y, 0.0500000007);

vec2 uv_ac1 = base_uv * _AltoCumulusCloudScale1 * 0.100000001 + _WindDirection.xz * TIME * _AltoCumulusCloudSpeed1 * 0.0500000007;
vec2 uv_ac2 = base_uv * _AltoCumulusCloudScale2 * 0.100000001 + _WindDirection.xz * TIME * _AltoCumulusCloudSpeed2 * 0.0500000007;
float ac = (texture(_AltoCumulusCloudLayer, uv_ac1).r + texture(_AltoCumulusCloudLayer, uv_ac2).g) * 0.5;
ac = clamp((ac - (1.0 - _AltoCumulusCloudDensity)) * _AltoCumulusIntensity, 0.0, 1.0);

vec2 uv_ci1 = base_uv * _CirrusCloudScale1 * 0.0500000007 + _WindDirection.xz * TIME * _CirrusCloudSpeed1 * 0.0500000007;
vec2 uv_ci2 = base_uv * _CirrusCloudScale2 * 0.0500000007 + _WindDirection.xz * TIME * _CirrusCloudSpeed2 * 0.0500000007;
float ci = (texture(_CirrusCloudLayer, uv_ci1).b + texture(_CirrusCloudLayer, uv_ci2).a) * 0.5 * _CirrusCloudDensity;

float sun_lit = max(dot(dir, normalize(_SunDirection)), 0.0);
vec3 col = mix(_CloudColor.rgb * 0.800000012, _SunColor.rgb, sun_lit * _AltoCumulusCloudShading);
float alpha = clamp((ac + ci * _CirrusCloudShading) * horizon_fade * (1.0 - _StormFade * 0.200000003), 0.0, 1.0);

ALBEDO = col;
ALPHA = alpha;
}
