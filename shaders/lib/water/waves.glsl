#ifndef LIB_WAVES_GLSL
#define LIB_WAVES_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/noise.glsl"

/* Su dalga yükseklik alanı, normal üretimi ve caustics. p = dünya xz. */

float waterHeight(vec2 p){
    float t = frameTimeCounter;
    float h = 0.0;
    h += sin(dot(p, vec2(0.80, 0.60)) * 1.15 + t * 1.10) * 0.50;
    h += sin(dot(p, vec2(-0.60, 0.90)) * 1.90 + t * 1.40) * 0.28;
    h += valueNoise(p * 1.30 + vec2(t * 0.15)) * 0.50;
    h += valueNoise(p * 3.10 - vec2(t * 0.22)) * 0.22;
    return h;
}

vec3 waterNormal(vec2 p){
#ifdef WATER_WAVES
    float e = 0.06;
    float hL = waterHeight(p - vec2(e, 0.0));
    float hR = waterHeight(p + vec2(e, 0.0));
    float hD = waterHeight(p - vec2(0.0, e));
    float hU = waterHeight(p + vec2(0.0, e));
    float s = WATER_NORMAL_STRENGTH;
    return normalize(vec3((hL - hR) * s, e * 2.0, (hD - hU) * s));
#else
    return vec3(0.0, 1.0, 0.0);
#endif
}

// Su tabanı ışık desenleri (yaklaşık)
float waterCaustics(vec2 p){
#ifdef WATER_CAUSTICS
    float t = frameTimeCounter * 0.5;
    vec2 q = p * 0.8;
    float c = 0.0;
    for (int i = 0; i < 3; i++){
        vec2 o = vec2(valueNoise(q + t), valueNoise(q.yx - t)) * 0.6;
        c += 1.0 - abs(sin((q.x + o.x) * 3.0) + sin((q.y + o.y) * 3.0)) * 0.5;
        q *= 1.7;
    }
    return pow(saturate(c / 3.0), 2.0);
#else
    return 1.0;
#endif
}

#endif // LIB_WAVES_GLSL
