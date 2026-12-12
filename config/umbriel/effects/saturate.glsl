// name: Saturated
// Strong colour boost (stronger than Vivid colors). 1.0 = original.

const float saturation = 1.5;

vec4 screen(vec2 uv) {
    vec4 c = umbriel_sample(uv);
    float luma = dot(c.rgb, vec3(0.299, 0.587, 0.114));
    return vec4(clamp(mix(vec3(luma), c.rgb, saturation), 0.0, 1.0), c.a);
}
