// Standalone sun-disk material, separated from the Sky3D sky pass.
// Copyright (c) 2023-2026 Cory Petkovsek and Contributors
// Copyright (c) 2021 J. Cuellar
// MIT License; see LICENSE.txt.

shader_type sky;

uniform vec4 sun_color : source_color = vec4(1.0, 0.78, 0.42, 1.0);
uniform float sun_angular_size = 0.018;
uniform float halo_size = 0.12;
uniform float halo_strength = 0.18;
uniform float intensity = 2.0;

void sky() {
    vec3 view_dir = normalize(EYEDIR);
    vec3 sun_dir = normalize(LIGHT0_DIRECTION);
    float angle = acos(clamp(dot(view_dir, sun_dir), -1.0, 1.0));
    float disk = 1.0 - smoothstep(sun_angular_size * 0.85, sun_angular_size, angle);
    float halo = exp(-angle / max(halo_size, 0.0001)) * halo_strength;
    COLOR = sun_color.rgb * (disk + halo) * intensity;
}
