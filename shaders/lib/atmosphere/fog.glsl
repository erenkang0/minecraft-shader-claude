#ifndef LIB_FOG_GLSL
#define LIB_FOG_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/atmosphere/sky.glsl"

/* Mesafe + yükseklik + sınır sisi. worldDir feet uzayında normalize edilmiş. */

vec3 applyFog(vec3 color, float dist, vec3 worldDir, bool isSky){
#if FOG_QUALITY == 0
    return color;
#else
    if (isSky) return color;

    float density = 0.0012 * FOG_DENSITY * (1.0 + rainStrength * 1.6);
    float fog = 1.0 - exp(-dist * density);

  #if FOG_QUALITY >= 2
    float pointY = eyeAltitude + worldDir.y * dist;
    float heightFog = exp(-max(pointY - 62.0, 0.0) * 0.025);
    fog = saturate(fog + heightFog * (1.0 - fog) * 0.5 * FOG_DENSITY);
  #endif

  #ifdef BORDER_FOG
    fog = max(fog, smoothstep(0.80, 1.0, dist / far));
  #endif

    vec3 fogCol = getSkyColor(worldDir) * getTheme(THEME).fogTint;
    fogCol += getSunlightColor() * pow(saturate(dot(worldDir, worldLightDir())), 6.0) * 0.25 * dayFactor();

    return mix(color, fogCol, saturate(fog));
#endif
}

#endif // LIB_FOG_GLSL
