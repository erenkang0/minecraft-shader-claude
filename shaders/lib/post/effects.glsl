#ifndef LIB_EFFECTS_GLSL
#define LIB_EFFECTS_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/noise.glsl"
#include "/lib/atmosphere/sky.glsl"

/* Lens/film stili son-aşama efektleri. */

// --- Isı dalgalanması (örnekleme öncesi UV ofseti) ---
vec2 heatHazeOffset(vec2 uv){
#ifdef HEAT_HAZE
    float w = sin(uv.y * 60.0 + frameTimeCounter * 4.0) * 0.5 + valueNoise(uv * 18.0 + frameTimeCounter);
    return vec2(w * 0.0016, 0.0);
#else
    return vec2(0.0);
#endif
}

// --- Kromatik sapma ---
vec3 chromaticAberration(sampler2D tex, vec2 uv, float amt){
    vec2 dir = uv - 0.5;
    vec2 off = dir * dot(dir, dir) * amt * 0.025;
    return vec3(texture(tex, uv + off).r, texture(tex, uv).g, texture(tex, uv - off).b);
}

// --- Keskinleştirme (highpass katkısı) ---
vec3 sharpenHighpass(sampler2D tex, vec2 uv){
    vec3 c = texture(tex, uv).rgb;
    vec3 n = texture(tex, uv + vec2(texelSize.x, 0.0)).rgb
           + texture(tex, uv - vec2(texelSize.x, 0.0)).rgb
           + texture(tex, uv + vec2(0.0, texelSize.y)).rgb
           + texture(tex, uv - vec2(0.0, texelSize.y)).rgb;
    return (c * 4.0 - n) * 0.25;
}

// --- Vinyet ---
vec3 applyVignette(vec3 c, vec2 uv, float strength){
    float d = length((uv - 0.5) * vec2(aspectRatio, 1.0));
    return c * (1.0 - smoothstep(0.5, 1.15, d) * strength);
}

// --- Film greni ---
vec3 applyFilmGrain(vec3 c, vec2 uv, float amt){
    float g = hash12(uv * vec2(viewWidth, viewHeight) + float(frameCounter & 511)) - 0.5;
    return c + g * amt * 0.06 * (0.4 + luma(c));
}

// --- Lens flare ---
vec3 applyLensFlare(vec3 color, vec2 uv){
#ifndef LENS_FLARE
    return color;
#else
    vec4 clip = gbufferProjection * vec4(sunPosition, 1.0);
    if (clip.w <= 0.0) return color;
    vec2 sunUV = clip.xy / clip.w * 0.5 + 0.5;
    if (clamp(sunUV, 0.0, 1.0) != sunUV) return color;

    float occ = step(0.9999, texture(depthtex0, sunUV).r);   // güneş gökyüzünde mi
    float vis = occ * dayFactor() * (1.0 - rainStrength);
    if (vis <= 0.0) return color;

    vec3 flare = vec3(0.0);
    vec2 dir = vec2(0.5) - sunUV;
    for (int i = 0; i < 5; i++){
        float fi = float(i);
        vec2 gp = sunUV + dir * (fi * 0.35);
        float d = length((uv - gp) * vec2(aspectRatio, 1.0));
        vec3 tint = mix(vec3(1.0, 0.7, 0.4), vec3(0.4, 0.7, 1.0), fract(fi * 0.27));
        flare += smoothstep(0.18, 0.0, d) * tint * (0.25 / (1.0 + fi));
    }
    float halo = smoothstep(0.40, 0.0, length((uv - (sunUV + dir * 0.5)) * vec2(aspectRatio, 1.0)));
    flare += halo * vec3(1.0, 0.85, 0.6) * 0.15;

    return color + flare * vis * getSunlightColor();
#endif
}

// --- Purkinje (gece mavi kayması) ---
vec3 applyPurkinje(vec3 c){
#ifndef PURKINJE
    return c;
#else
    float l = luma(c);
    float night = smoothstep(0.25, 0.0, l) * (1.0 - dayFactor() * 0.5);
    vec3 scotopic = vec3(l) * vec3(0.55, 0.75, 1.35);
    return mix(c, scotopic, night * 0.5);
#endif
}

// --- Buz kaplama (ekran kenarları) ---
vec3 applyFrost(vec3 c, vec2 uv){
#ifndef FROST_OVERLAY
    return c;
#else
    float d = length((uv - 0.5) * vec2(aspectRatio, 1.0));
    float mask = smoothstep(0.55, 1.05, d);
    float ice = fbm(uv * 26.0, 4);
    vec3 frostCol = vec3(0.85, 0.93, 1.0);
    return mix(c, mix(c, frostCol, 0.5) + ice * 0.05, mask);
#endif
}

#endif // LIB_EFFECTS_GLSL
