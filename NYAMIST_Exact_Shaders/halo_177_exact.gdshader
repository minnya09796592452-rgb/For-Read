// Exact 1:1 Port of Stranded Deep 'Beam Team/Atmosohere/Halo' (PathID=177, SHA=d22ff4043ac839ca)
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 _TintColor : source_color = vec4(0.5, 0.5, 0.5, 0.5);
uniform sampler2D _MainTex : source_color, filter_linear_mipmap, repeat_clamp;
uniform vec4 _MainTex_ST = vec4(1.0, 1.0, 0.0, 0.0);

void fragment() {
vec2 uv = UV * _MainTex_ST.xy + _MainTex_ST.zw;
vec4 tex = texture(_MainTex, uv);
vec4 col = tex * _TintColor * 2.0;
ALBEDO = col.rgb;
ALPHA = clamp(col.a, 0.0, 1.0);
}
