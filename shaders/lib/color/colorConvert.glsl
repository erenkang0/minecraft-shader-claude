#ifndef LIB_COLORCONVERT_GLSL
#define LIB_COLORCONVERT_GLSL
#include "/lib/common.glsl"

/* Renk uzayı dönüşümleri ve derecelendirme yardımcıları. */

vec3 rgb2hsv(vec3 c){
    vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
    float d = q.x - min(q.w, q.y);
    return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + EPS)), d / (q.x + EPS), q.x);
}
vec3 hsv2rgb(vec3 c){
    vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
    return c.z * mix(vec3(1.0), saturate(p - 1.0), c.y);
}

// Tanner Helland yaklaşık blackbody (Kelvin -> RGB)
vec3 kelvinToRGB(float k){
    k = clamp(k, 1000.0, 40000.0) / 100.0;
    float r, g, b;
    r = (k <= 66.0) ? 255.0 : 329.698727446 * pow(max(k - 60.0, 1.0), -0.1332047592);
    g = (k <= 66.0) ? (99.4708025861 * log(max(k, 1.0)) - 161.1195681661)
                    : (288.1221695283 * pow(max(k - 60.0, 1.0), -0.0755148492));
    b = (k >= 66.0) ? 255.0 : ((k <= 19.0) ? 0.0 : (138.5177312231 * log(max(k - 10.0, 1.0)) - 305.0447927307));
    return clamp(vec3(r, g, b) / 255.0, 0.0, 1.0);
}
vec3 whiteBalance(vec3 col, float kelvin){
    return col * (kelvinToRGB(kelvin) / kelvinToRGB(6500.0));
}

vec3 applySaturation(vec3 c, float s){ return mix(vec3(luma(c)), c, s); }
vec3 applyVibrance(vec3 c, float v){
    float sat = maxOf(c) - minOf(c);
    return mix(vec3(luma(c)), c, 1.0 + v * (1.0 - sat));
}
vec3 applyContrast(vec3 c, float k){ return (c - 0.5) * k + 0.5; }

// Sinematik renk ayrımı: gölge/highlight tonlama
vec3 splitTone(vec3 c, vec3 shadowTint, vec3 highlightTint){
    float l = luma(c);
    vec3 sh = c * mix(shadowTint, vec3(1.0), l);
    return mix(sh, c * highlightTint, l);
}

#endif // LIB_COLORCONVERT_GLSL
