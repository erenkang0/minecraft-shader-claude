#ifndef LIB_NOISE_GLSL
#define LIB_NOISE_GLSL
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"

/* Hash, value-noise, fbm ve dither/temporal için gradyan gürültüler. */

float hash11(float p){ p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }
float hash12(vec2 p){ vec3 p3 = fract(vec3(p.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
vec2  hash22(vec2 p){ vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.xx + p3.yz) * p3.zy); }

float valueNoise(vec2 p){
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash12(i), b = hash12(i + vec2(1, 0));
    float c = hash12(i + vec2(0, 1)), d = hash12(i + vec2(1, 1));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}
float fbm(vec2 p, const int oct){
    float s = 0.0, a = 0.5;
    for (int i = 0; i < oct; i++){ s += a * valueNoise(p); p = p * 2.02 + 11.7; a *= 0.5; }
    return s;
}

// Interleaved gradient noise — PCF/SSAO döndürme ve dither için ideal
float ign(vec2 px){ return fract(52.9829189 * fract(0.06711056 * px.x + 0.00583715 * px.y)); }
float ignTemporal(vec2 px){ return fract(ign(px) + float(frameCounter & 1023) * PHI); }

// noisetex tabanlı mavi-gürültü benzeri
float blueNoise(vec2 uv){
    return texture(noisetex, uv * vec2(viewWidth, viewHeight) / float(noiseTextureResolution)).r;
}
float blueNoiseTemporal(vec2 uv){ return fract(blueNoise(uv) + float(frameCounter & 1023) * PHI); }

#endif // LIB_NOISE_GLSL
