// name: Posterize
// Reduces colours to a few steps per channel, for a comic / poster look.

const float levels = 4.0;

vec4 screen(vec2 uv) {
    vec4 c = umbriel_sample(uv);
    vec3 p = floor(c.rgb * levels + 0.5) / levels;
    return vec4(p, c.a);
}
