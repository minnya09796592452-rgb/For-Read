// Exact 1:1 Port of Stranded Deep 'Beam Team/Atmosphere/Moon' (PathID=173, SHA=2b99f65e02e86320)
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;

uniform vec4 _Color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform sampler2D _MainTex : source_color, filter_linear_mipmap, repeat_clamp;
uniform vec4 _MainTex_ST = vec4(1.0, 1.0, 0.0, 0.0);
uniform float _Intensity = 5.0;
uniform float _StormFade = 0.0;

void fragment() {
vec2 uv = UV * _MainTex_ST.xy + _MainTex_ST.zw;
vec4 tex = texture(_MainTex, uv);
float fade = 1.0 - _StormFade;
vec3 moon_col = tex.rgb * _Color.rgb * _Intensity * fade;
ALBEDO = moon_col;
ALPHA = tex.a * _Color.a * fade;
}
