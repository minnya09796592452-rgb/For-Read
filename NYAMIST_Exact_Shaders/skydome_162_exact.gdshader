// Exact 1:1 Port of Stranded Deep 'Beam Team/Atmosphere/Skydome' (PathID=162, SHA=60911a68011aa85b)
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never;

uniform vec4 _Color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform sampler2D _StarTex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D _SkyMap : source_color, filter_linear, repeat_clamp;
uniform float _Speed = 0.10000000149011612;

uniform vec3 _SunDirection = vec3(0.15680805, -0.85624409, 0.49219635);
uniform vec3 _SunPosition = vec3(0.0, 1000.0, 0.0);
uniform vec4 _SunColor : source_color = vec4(0.96309268, 0.95214945, 0.92107034, 1.0);
uniform float _StormFade = 0.0;
uniform float _ShootLightIntensity = 0.0;

varying vec3 vs_TEXCOORD0;
varying vec2 vs_TEXCOORD1;

void vertex() {
vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
vs_TEXCOORD0 = world_pos;

vec3 dir = VERTEX * inversesqrt(dot(VERTEX, VERTEX));
float denom = max(dir.y, 0.0500000007);
vec2 star_uv = dir.xz / vec2(denom);
vs_TEXCOORD1 = vec2(TIME) * vec2(_Speed) + star_uv;
}

void fragment() {
vec3 u_xlat0 = texture(_StarTex, vs_TEXCOORD1).xyz;
u_xlat0 = u_xlat0 * (_Color.xyz * vec3(0.8, 0.803333342, 0.663333356));

float u_xlat12 = (-_StormFade) + 1.0;
vec3 u_xlat1 = vs_TEXCOORD0 - CAMERA_POSITION_WORLD;
u_xlat1 = u_xlat1 * inversesqrt(dot(u_xlat1, u_xlat1));

// Exact spherical UV constants from Skydome (162) GLSL
vec2 sky_uv = u_xlat1.xz * vec2(0.00200000009, 0.453999996) + vec2(0.5, 0.5);
vec3 u_xlat2 = texture(_SkyMap, sky_uv).xyz;

u_xlat0 = u_xlat0 * vec3(u_xlat12) + u_xlat2;

// Lightning flash in sky
u_xlat2 = _SunPosition - vs_TEXCOORD0;
u_xlat2 = u_xlat2 * inversesqrt(dot(u_xlat2, u_xlat2));
u_xlat12 = max(dot(u_xlat2, _SunDirection), 0.0);
u_xlat0 = vec3(_ShootLightIntensity) * vec3(u_xlat12) + u_xlat0;

// Exact Henyey-Greenstein Mie Sun Disc & Corona Halo (g = 0.99 -> -1.98000002, 1.98010004)
float cos_theta = dot(u_xlat1, _SunDirection);
float hg_denom = cos_theta * (-1.98000002) + 1.98010004;
float hg_pow = exp2(log2(max(hg_denom, 0.0100164423)) * 1.5);
float sun_disc = (0.100000001 / hg_pow) * 0.909203291 * 0.00350000011;

// Reference literal 9.99999975e-05 threshold check from original GLSL
sun_disc = max(sun_disc, 9.99999975e-05);

ALBEDO = vec3(sun_disc) * _SunColor.xyz + u_xlat0;
ALPHA = 1.0;
}
