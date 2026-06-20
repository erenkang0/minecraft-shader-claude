#ifndef LIB_TAA_GLSL
#define LIB_TAA_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"

/* Reprojeksiyon + komşuluk kırpma (neighborhood clamp) ile temporal AA. */

vec3 applyTAA(vec3 current, vec2 uv, float depth){
#ifndef TAA
    return current;
#else
    vec3 viewPos = screenToView(vec3(uv, depth));
    vec3 feet    = viewToFeet(viewPos);
    vec3 prev    = feetToPrevScreen(feet);
    if (clamp(prev.xy, 0.0, 1.0) != prev.xy) return current;

    vec3 hist = texture(colortex4, prev.xy).rgb;

    // komşuluk min/max kutusu
    vec3 cmin = current, cmax = current;
    for (int x = -1; x <= 1; x++)
    for (int y = -1; y <= 1; y++){
        vec3 s = texture(colortex0, uv + vec2(x, y) * texelSize).rgb;
        cmin = min(cmin, s);
        cmax = max(cmax, s);
    }
    hist = clamp(hist, cmin, cmax);

    float vel = length((prev.xy - uv) * vec2(viewWidth, viewHeight));
    float blend = 0.92 * exp(-vel * 0.02);
    if (depth >= 1.0) blend = min(blend, 0.85);

    return mix(current, hist, blend);
#endif
}

#endif // LIB_TAA_GLSL
