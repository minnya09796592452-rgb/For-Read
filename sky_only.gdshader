shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 horizon_color : source_color = vec3(0.52, 0.66, 0.86);
uniform vec3 zenith_color : source_color = vec3(0.08, 0.22, 0.48);
uniform vec3 sun_color : source_color = vec3(1.0, 0.9922, 0.9853);
uniform vec3 sun_direction = vec3(0.0, 0.0, 1.0);

varying vec3 sky_direction;

void vertex() {
    sky_direction = normalize(VERTEX);
}

void fragment() {
    vec3 direction = normalize(sky_direction);

    float height_factor = smoothstep(-0.15, 0.75, direction.y);
    vec3 sky_color = mix(horizon_color, zenith_color, height_factor);

    float sun_dot = max(
        dot(direction, normalize(sun_direction)),
        0.0
    );

    float sun_disc = smoothstep(
        cos(radians(0.32)),
        cos(radians(0.22)),
        sun_dot
    );

    float sun_glow = pow(sun_dot, 48.0) * 0.25;

    vec3 final_color = sky_color;
    final_color += sun_color * sun_glow;
    final_color = mix(final_color, sun_color, sun_disc);

    ALBEDO = final_color;
}
