// name: Night light
// Warm tint for late-night screens (less blue light).

const vec3 tint = vec3(1.0, 0.85, 0.65);

vec4 screen(vec2 uv) {
    vec4 c = umbriel_sample(uv);
    return vec4(c.rgb * tint, c.a);
}
