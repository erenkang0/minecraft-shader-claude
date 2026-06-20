#ifndef LIB_TAAJITTER_GLSL
#define LIB_TAAJITTER_GLSL
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"

/* Vertex aşamasında projeksiyona uygulanan alt-piksel jitter (TAA için). */

// Not: Gerçek alt-piksel jitter ayrı hız buffer'ı gerektirir; titremeyi önlemek için
// kapalı tutuluyor. TAA yine de geçmiş-karışımı ile parıltıyı (specular/gölge) azaltır.
vec2 taaJitter(){
    return vec2(0.0);
}

#endif // LIB_TAAJITTER_GLSL
