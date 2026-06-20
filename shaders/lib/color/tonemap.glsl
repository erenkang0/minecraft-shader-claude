#ifndef LIB_TONEMAP_GLSL
#define LIB_TONEMAP_GLSL
#include "/lib/common.glsl"
#include "/lib/settings.glsl"

/* Tüm tonemap operatörleri LINEER LDR döndürür; gama final aşamada uygulanır. */

vec3 tonemapReinhard(vec3 c){ return c / (1.0 + luma(c)); }

// Narkowicz 2015 — ACES filmic yaklaşık
vec3 tonemapACES(vec3 x){
    const float a = 2.51, b = 0.03, c = 2.43, d = 0.59, e = 0.14;
    return saturate((x * (a * x + b)) / (x * (c * x + d) + e));
}

vec3 uncharted2Partial(vec3 x){
    const float A = 0.15, B = 0.50, C = 0.10, D = 0.20, E = 0.02, F = 0.30;
    return ((x * (A * x + C * B) + D * E) / (x * (A * x + B) + D * F)) - E / F;
}
vec3 tonemapUncharted2(vec3 c){
    vec3 cur = uncharted2Partial(c * 2.0);
    vec3 wht = uncharted2Partial(vec3(11.2));
    return saturate(cur / wht);
}

// AgX (kompakt yaklaşık) — lineer döndürür
vec3 agxContrast(vec3 x){
    vec3 x2 = x * x, x4 = x2 * x2;
    return 15.5 * x4 * x2 - 40.14 * x4 * x + 31.96 * x4 - 6.868 * x2 * x + 0.4298 * x2 + 0.1191 * x - 0.00232;
}
vec3 tonemapAgX(vec3 col){
    const mat3 m = mat3(0.842479062253094, 0.0423282422610123, 0.0423756549057051,
                        0.0784335999999992, 0.878468636469772,  0.0784336,
                        0.0792237451477643, 0.0791661274605434, 0.879142973793104);
    const mat3 mi = mat3( 1.19687900512017,  -0.0528968517574562, -0.0529716355144438,
                         -0.0980208811401368, 1.15190312990417,   -0.0980434501171241,
                         -0.0990297440797205,-0.0989611768448433,  1.15107367264116);
    const float mn = -12.47393, mx = 4.026069;
    col = m * col;
    col = clamp(log2(max(col, 1e-10)), mn, mx);
    col = (col - mn) / (mx - mn);
    col = agxContrast(col);
    col = mi * col;
    return pow(max(col, 0.0), vec3(2.2));
}

vec3 applyTonemap(vec3 c){
    #if TONEMAP == 1
        return tonemapReinhard(c);
    #elif TONEMAP == 2
        return tonemapUncharted2(c);
    #elif TONEMAP == 3
        return tonemapAgX(c);
    #else
        return tonemapACES(c);
    #endif
}

#endif // LIB_TONEMAP_GLSL
