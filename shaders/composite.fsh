#version 330 compatibility
// Volumetrik ışık (god rays) + mesafe/su sisi.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/util/noise.glsl"
#include "/lib/atmosphere/sky.glsl"
#include "/lib/atmosphere/fog.glsl"
#include "/lib/water/waterFog.glsl"
#include "/lib/lighting/shadows.glsl"

in vec2 texcoord;

vec3 volumetricLight(vec2 uv, float depth){
#ifndef VOLUMETRIC_LIGHT
    return vec3(0.0);
#else
    vec3 viewEnd = screenToView(vec3(uv, min(depth, 0.9999999)));
    float maxDist = (depth >= 1.0) ? shadowDistance : min(length(viewEnd), shadowDistance);
    vec3 dirView = normalize(viewEnd);
    int N = VL_SAMPLES;
    float dither = blueNoiseTemporal(uv);
    float stepSize = maxDist / float(N);
    float phase = 0.4 + 0.6 * pow(saturate(dot(dirView, normalize(shadowLightPosition))), 8.0);

    vec3 accum = vec3(0.0);
    for (int i = 0; i < N; i++){
        float t = (float(i) + dither) * stepSize;
        vec3 feet = viewToFeet(dirView * t);
        accum += getShadow(feet, 1.0);
    }
    accum /= float(N);
    return getSunlightColor() * accum * phase * VL_STRENGTH * 0.6 * (1.0 - rainStrength * 0.4);
#endif
}

/* DRAWBUFFERS:0 */
void main(){
    vec3 color = texture(colortex0, texcoord).rgb;
    float depth = texture(depthtex0, texcoord).r;
    vec3 viewPos = screenToView(vec3(texcoord, depth));
    vec3 feet = viewToFeet(viewPos);
    vec3 worldDir = normalize(feet);
    float dist = length(feet);

    if (isEyeInWater == 1){
        color = applyWaterFog(color, min(dist, far));
    } else {
        color = applyFog(color, dist, worldDir, depth >= 1.0);
        color += volumetricLight(texcoord, depth);
    }

    gl_FragData[0] = vec4(color, 1.0);
}
