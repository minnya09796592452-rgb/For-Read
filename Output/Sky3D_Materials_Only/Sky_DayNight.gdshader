// Derived from Sky3D atmospheric-scattering concepts.
// Copyright (c) 2023-2026 Cory Petkovsek and Contributors
// Copyright (c) 2021 J. Cuellar
// MIT License; see LICENSE.txt.

shader_type sky;

uniform vec4 day_tint : source_color = vec4(0.72, 0.83, 1.0, 1.0);
uniform vec4 horizon_tint : source_color = vec4(1.0, 0.55, 0.30, 1.0);
uniform vec4 night_tint : source_color = vec4(0.012, 0.018, 0.045, 1.0);
uniform float atmosphere_strength = 1.0;
uniform float horizon_falloff = 2.5;
uniform float exposure = 1.0;
uniform float horizon_offset = 0.0;

void sky() {
    vec3 view_dir = normalize(EYEDIR);
    vec3 sun_dir = normalize(LIGHT0_DIRECTION);
    float sun_height = clamp(sun_dir.y, -1.0, 1.0);
    float day_factor = smoothstep(-0.18, 0.22, sun_height);
    float twilight = 1.0 - smoothstep(0.0, 0.55, abs(sun_height));
    float horizon = exp(-abs(view_dir.y - horizon_offset) * max(horizon_falloff, 0.01));
    float mu = max(dot(view_dir, sun_dir), 0.0);
    float rayleigh = 0.35 + 0.65 * pow(max(0.0, 1.0 - dot(view_dir, vec3(0.0, 1.0, 0.0))), 2.0);
    vec3 day_sky = mix(day_tint.rgb * (0.35 + 0.65 * rayleigh), horizon_tint.rgb, horizon * twilight);
    day_sky *= 0.35 + 0.65 * day_factor;
    vec3 night_sky = night_tint.rgb * (0.55 + 0.45 * rayleigh);
    vec3 color = mix(night_sky, day_sky, day_factor);
    color += day_tint.rgb * pow(mu, 8.0) * 0.025 * atmosphere_strength;
    COLOR = vec3(1.0) - exp(-max(color, vec3(0.0)) * exposure * atmosphere_strength);
}
