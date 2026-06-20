#ifndef LIB_CLOUDS_GLSL
#define LIB_CLOUDS_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/noise.glsl"
#include "/lib/atmosphere/sky.glsl"

/* 2B bulut katmanı; VOLUMETRIC_CLOUDS açıkken ince dilimli raymarch. */

float cloudDensity(vec2 p){
    float n = fbm(p * 0.45, 5);
    float cov = mix(0.62, 0.18, CLOUD_COVERAGE);
    return smoothstep(cov, cov + 0.28, n);
}

vec4 getClouds(vec3 worldDir){
    if (worldDir.y <= 0.015) return vec4(0.0);

    float baseH = CLOUD_HEIGHT - eyeAltitude;
    vec2 wind = vec2(frameTimeCounter * 0.012, frameTimeCounter * 0.007);

#ifdef VOLUMETRIC_CLOUDS
    const int STEPS = 8;
    float thickness = 30.0;
    float acc = 0.0, litAcc = 0.0;
    for (int i = 0; i < STEPS; i++){
        float h = baseH + thickness * (float(i) / float(STEPS) - 0.5);
        if (h <= 1.0) continue;
        float t = h / worldDir.y;
        vec2 cp = (worldDir.xz * t + cameraPosition.xz) * 0.0026 + wind;
        float d = cloudDensity(cp);
        acc += d;
        litAcc += cloudDensity(cp + worldSunDir().xz * 0.06) * d;
    }
    float density = saturate(acc / float(STEPS) * 1.4);
    float shade = saturate(1.0 - litAcc / max(acc, 0.001));
#else
    float t = baseH / worldDir.y;
    vec2 cp = (worldDir.xz * t + cameraPosition.xz) * 0.0026 + wind;
    float density = cloudDensity(cp);
    float shade = smoothstep(0.0, 0.6, cloudDensity(cp + worldSunDir().xz * 0.06));
#endif

    density *= smoothstep(0.015, 0.16, worldDir.y);
    density *= (1.0 - rainStrength * 0.25);
    if (density <= 0.002) return vec4(0.0);

    vec3 lit = getSunlightColor() * 1.4;
    vec3 dark = getSkyAmbientColor() * 1.1;
    vec3 col = mix(dark, lit, mix(0.4, 1.0, shade));
    col = mix(col, col * vec3(0.70, 0.72, 0.80), rainStrength * 0.5);
    return vec4(col, density * 0.92);
}

#endif // LIB_CLOUDS_GLSL
