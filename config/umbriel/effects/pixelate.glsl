// name: Pixelate
// Blocky, low-resolution look (block size is in screen pixels).

const float block = 6.0;

vec4 screen(vec2 uv) {
    vec2 cells = umbriel_size / block;
    vec2 snapped = (floor(uv * cells) + 0.5) / cells;
    return umbriel_sample(snapped);
}
