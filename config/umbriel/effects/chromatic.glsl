// name: Chromatic aberration
// Splits the colour channels slightly towards the edges, like a cheap lens.

const float amount = 0.0035;

vec4 screen(vec2 uv) {
    vec2 dir = uv - vec2(0.5);
    float r = umbriel_sample(uv + dir * amount).r;
    vec4 g = umbriel_sample(uv);
    float b = umbriel_sample(uv - dir * amount).b;
    return vec4(r, g.g, b, g.a);
}
