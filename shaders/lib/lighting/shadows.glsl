#ifndef LIB_SHADOWS_GLSL
#define LIB_SHADOWS_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/noise.glsl"

/* Gölge haritası örnekleme: distortion + PCF yumuşatma + renkli gölge. */

#define SHADOW_DISTORT 0.85

vec3 getShadowClip(vec3 feetPos){
    vec3 shadowView = (shadowModelView * vec4(feetPos, 1.0)).xyz;
    vec4 clip = shadowProjection * vec4(shadowView, 1.0);
    return clip.xyz / clip.w;
}
float shadowDistortFactor(vec2 xy){ return 1.0 - SHADOW_DISTORT + length(xy) * SHADOW_DISTORT; }

vec3 shadowClipToScreen(vec3 clip){
    clip.xy /= shadowDistortFactor(clip.xy);
    return clip * 0.5 + 0.5;
}

vec3 shadowAt(vec2 uv, float depth, float bias){
    float opaque = step(depth - bias, texture(shadowtex1, uv).r); // 1 = opak engel yok
#ifdef COLORED_SHADOWS
    if (opaque < 0.5) return vec3(0.0);                              // opak gölge
    float trans = step(depth - bias, texture(shadowtex0, uv).r);    // 1 = önünde hiçbir şey yok
    if (trans > 0.5) return vec3(1.0);
    vec4 sc = texture(shadowcolor0, uv);                             // saydam -> renkli ışık
    return mix(vec3(1.0), sc.rgb * 1.2, sc.a);
#else
    return vec3(opaque);
#endif
}

// feetPos: kamera-merkezli sahne konumu; NoL: ışık-normal çarpımı
vec3 getShadow(vec3 feetPos, float NoL){
#ifndef SHADOWS
    return vec3(saturate(sign(NoL)));
#else
    if (NoL <= 0.0) return vec3(0.0);

    vec3 clip = getShadowClip(feetPos);
    vec3 ss = shadowClipToScreen(clip);

    vec2 edge = abs(ss.xy * 2.0 - 1.0);
    float edgeMax = max(edge.x, edge.y);
    if (edgeMax >= 1.0) return vec3(1.0);              // harita dışı -> ambient ışık
    float edgeFade = saturate((edgeMax - 0.82) / 0.18);

    float bias = mix(0.00035, 0.0018, 1.0 - NoL) / max(shadowDistortFactor(clip.xy), 0.2);

  #ifdef SHADOW_FILTER
    float rot = ignTemporal(gl_FragCoord.xy) * TAU;
    float c = cos(rot), s = sin(rot);
    mat2 rm = mat2(c, -s, s, c);
    float radius = (0.55 + SHADOW_SOFTNESS) / float(shadowMapResolution);
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int x = -SHADOW_SAMPLES; x <= SHADOW_SAMPLES; x++)
    for (int y = -SHADOW_SAMPLES; y <= SHADOW_SAMPLES; y++){
        vec2 o = rm * vec2(float(x), float(y)) * radius;
        sum += shadowAt(ss.xy + o, ss.z, bias);
        total += 1.0;
    }
    vec3 sh = sum / total;
  #else
    vec3 sh = shadowAt(ss.xy, ss.z, bias);
  #endif

    return mix(sh, vec3(1.0), edgeFade);
#endif
}

#endif // LIB_SHADOWS_GLSL
