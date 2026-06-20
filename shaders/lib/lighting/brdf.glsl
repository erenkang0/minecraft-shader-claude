#ifndef LIB_BRDF_GLSL
#define LIB_BRDF_GLSL
#include "/lib/common.glsl"

/* Fiziksel tabanlı specular (Cook-Torrance / GGX). */

float D_GGX(float NoH, float rough){
    float a = rough * rough;
    float a2 = a * a;
    float d = (NoH * a2 - NoH) * NoH + 1.0;
    return a2 / (PI * d * d + EPS);
}
float V_SmithGGXCorrelated(float NoV, float NoL, float rough){
    float a = rough * rough;
    float gv = NoL * (NoV * (1.0 - a) + a);
    float gl = NoV * (NoL * (1.0 - a) + a);
    return 0.5 / (gv + gl + EPS);
}
vec3 F_Schlick(float VoH, vec3 f0){ return f0 + (1.0 - f0) * pow5(1.0 - VoH); }

vec3 specularBRDF(vec3 N, vec3 V, vec3 L, vec3 f0, float rough){
    vec3 H = normalize(V + L);
    float NoH = saturate(dot(N, H));
    float NoV = saturate(dot(N, V)) + 1e-4;
    float NoL = saturate(dot(N, L));
    float VoH = saturate(dot(V, H));
    float D = D_GGX(NoH, rough);
    float Vis = V_SmithGGXCorrelated(NoV, NoL, rough);
    vec3  F = F_Schlick(VoH, f0);
    return max(D * Vis * F, 0.0);
}

// Yansımalar için pürüzlülüğe duyarlı fresnel
vec3 envFresnel(float NoV, vec3 f0, float rough){
    return f0 + (max(vec3(1.0 - rough), f0) - f0) * pow5(1.0 - saturate(NoV));
}

#endif // LIB_BRDF_GLSL
