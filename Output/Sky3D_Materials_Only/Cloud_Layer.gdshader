// Standalone procedural cloud-layer material, separated from the Sky3D sky pass.
// Copyright (c) 2023-2026 Cory Petkovsek and Contributors
// Copyright (c) 2021 J. Cuellar
// MIT License; see LICENSE.txt.

shader_type sky;

uniform vec4 cloud_day_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 cloud_night_color : source_color = vec4(0.10, 0.13, 0.20, 1.0);
uniform float cloud_coverage : hint_range(0.0, 1.0) = 0.52;
uniform float cloud_softness : hint_range(0.001, 0.5) = 0.12;
uniform float cloud_scale = 3.0;
uniform float cloud_speed = 0.015;
uniform float cloud_opacity : hint_range(0.0, 1.0) = 0.8;
uniform vec2 wind_direction = vec2(1.0, 0.25);

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}
float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += noise2(p) * a;
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}
void sky() {
    vec3 dir = normalize(EYEDIR);
    vec2 uv = dir.xz / max(abs(dir.y) + 0.18, 0.18);
    uv *= cloud_scale;
    uv += wind_direction * TIME * cloud_speed;
    float n = fbm(uv);
    float threshold = 1.0 - cloud_coverage;
    float density = smoothstep(threshold, threshold + cloud_softness, n);
    float day = smoothstep(-0.15, 0.25, LIGHT0_DIRECTION.y);
    vec3 tint = mix(cloud_night_color.rgb, cloud_day_color.rgb, day);
    COLOR = tint * density * cloud_opacity;
    ALPHA = density * cloud_opacity;
}
