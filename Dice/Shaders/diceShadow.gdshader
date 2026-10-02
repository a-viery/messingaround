shader_type canvas_item;

uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 0.3); 
uniform vec2 offset = vec2(0.0, 20.0);
uniform float blur_amount : hint_range(0.0, 10.0) = 2.0;
uniform float fade_distance : hint_range(0.1, 1.0) = 0.35;
uniform float dither_brightness : hint_range(0.5, 3.0) = 1.5;

float random_noise(vec2 coord) {
    return fract(sin(dot(coord.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

void vertex() {
    VERTEX += offset;
}

void fragment() {
    vec2 ps = TEXTURE_PIXEL_SIZE * blur_amount;
    vec4 col = vec4(0.0);
    float total_weight = 0.0;
    
    for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
            float fx = float(x);
            float fy = float(y);
            float weight = exp(-(fx * fx + fy * fy) / (2.0 * 1.5 * 1.5));
            col += texture(TEXTURE, UV + vec2(fx, fy) * ps) * weight;
            total_weight += weight;
        }
    }
    col /= total_weight;
    
    // --- DISTANCE FADING LOGIC ---
    float distance_from_center = distance(UV, vec2(0.5, 0.5));
    float edge_fade = smoothstep(0.5, fade_distance, distance_from_center);
    
    float base_alpha = min(col.a * shadow_color.a, 0.3);
    float final_fade = base_alpha * edge_fade;
    
    // --- STEPPED / BANDED DITHERING LOGIC ---
    float noise_threshold = random_noise(FRAGCOORD.xy) * dither_brightness;
    
    float normalized_fade = final_fade * 3.333;
    
    float final_alpha = 0.3; 
    
    if (normalized_fade < noise_threshold) {
       //half-dark pixels
        if (normalized_fade * 2.0 >= noise_threshold) {
            final_alpha = 0.15; 
        } else {
            discard; // Fully transparent
        }
    }
    
    COLOR = vec4(shadow_color.rgb, final_alpha);
}
