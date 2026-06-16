#ifndef LIB_WATERFOG_GLSL
#define LIB_WATERFOG_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/atmosphere/sky.glsl"

/* Su altı emilim (absorption) + saçılım sisi. */

vec3 waterFogColor(){
    vec3 c = vec3(0.04, 0.20, 0.30);
    return c * (0.30 + 0.70 * dayFactor());
}

vec3 applyWaterFog(vec3 color, float dist){
#ifdef WATER_FOG
    vec3 absorb = vec3(0.46, 0.16, 0.12);            // kırmızı en hızlı emilir
    vec3 trans  = exp(-absorb * dist * WATER_FOG_DENSITY * 0.5);
    return mix(waterFogColor(), color, trans);
#else
    return color;
#endif
}

#endif // LIB_WATERFOG_GLSL
