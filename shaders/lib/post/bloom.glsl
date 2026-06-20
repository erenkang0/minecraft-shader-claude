#ifndef LIB_BLOOM_GLSL
#define LIB_BLOOM_GLSL
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"

/* HDR parlak-geçiş + ayrılabilir Gauss bulanıklaştırma. */

vec3 brightPass(vec3 c){
    float l = luma(c);
    return c * smoothstep(0.55, 1.6, l);
}

// dir: her örnek için texel ofseti (yön + aralık)
vec3 blurAxis(sampler2D tex, vec2 uv, vec2 dir){
    const float w0 = 0.227027, w1 = 0.1945946, w2 = 0.1216216, w3 = 0.054054, w4 = 0.016216;
    vec3 r = texture(tex, uv).rgb * w0;
    r += texture(tex, uv + dir * 1.0).rgb * w1;
    r += texture(tex, uv - dir * 1.0).rgb * w1;
    r += texture(tex, uv + dir * 2.0).rgb * w2;
    r += texture(tex, uv - dir * 2.0).rgb * w2;
    r += texture(tex, uv + dir * 3.0).rgb * w3;
    r += texture(tex, uv - dir * 3.0).rgb * w3;
    r += texture(tex, uv + dir * 4.0).rgb * w4;
    r += texture(tex, uv - dir * 4.0).rgb * w4;
    return r;
}

#endif // LIB_BLOOM_GLSL
