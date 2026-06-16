#ifndef LIB_ENCODING_GLSL
#define LIB_ENCODING_GLSL
#include "/lib/common.glsl"

/* G-buffer kodlama: octahedral normal + materyal kimliği. */

vec2 signNotZero(vec2 v){ return vec2(v.x >= 0.0 ? 1.0 : -1.0, v.y >= 0.0 ? 1.0 : -1.0); }

// Birim normal (vec3) -> [0,1] iki bileşen
vec2 encodeNormal(vec3 n){
    n /= (abs(n.x) + abs(n.y) + abs(n.z) + EPS);
    vec2 e = (n.z >= 0.0) ? n.xy : (1.0 - abs(n.yx)) * signNotZero(n.xy);
    return e * 0.5 + 0.5;
}
vec3 decodeNormal(vec2 e){
    e = e * 2.0 - 1.0;
    vec3 n = vec3(e.xy, 1.0 - abs(e.x) - abs(e.y));
    float t = saturate(-n.z);
    n.xy += signNotZero(n.xy) * -t;
    return normalize(n);
}

float encodeMatID(float id){ return id / 255.0; }
float decodeMatID(float v){ return floor(v * 255.0 + 0.5); }

#endif // LIB_ENCODING_GLSL
