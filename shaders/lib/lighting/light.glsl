#ifndef LIB_LIGHT_GLSL
#define LIB_LIGHT_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/atmosphere/sky.glsl"
#include "/lib/lighting/shadows.glsl"
#include "/lib/lighting/brdf.glsl"

/* Ana ışık birleştirici: doğrudan (gölgeli) + ambient + blocklight + emisyon + specular. */

vec3 blocklightTint(){
#if BLOCKLIGHT_TINT == 1
    return vec3(1.00, 0.58, 0.30);
#elif BLOCKLIGHT_TINT == 2
    return vec3(0.62, 0.80, 1.00);
#else
    return vec3(1.00, 0.83, 0.66);
#endif
}

vec3 calculateLighting(vec3 albedo, vec3 Nview, vec2 lm, float matID,
                       float smoothness, float metalness, float emission,
                       vec3 viewPos, float ao){
    vec3 feetPos = viewToFeet(viewPos);
    vec3 Nworld  = normalize(viewToFeetDir(Nview));
    vec3 Lworld  = worldLightDir();
    float NoL = dot(Nworld, Lworld);

    // subsurface (yaprak / geçirgen)
    float sss = (matIs(matID, MAT_FOLIAGE) || matIs(matID, MAT_SSS)) ? 0.6 : 0.0;
    float diffuse = saturate(mix(NoL, NoL * 0.5 + 0.5, sss));
    vec3 shadow = getShadow(feetPos, NoL + sss * 0.5);

    vec3 sunCol = getSunlightColor();
    vec3 direct = sunCol * diffuse * shadow;

    // specular (view-space)
    vec3 V  = normalize(-viewPos);
    vec3 Lv = normalize(shadowLightPosition);
    float rough = clamp(pow2(1.0 - smoothness), 0.0040, 1.0);
    vec3 f0 = mix(vec3(0.04), albedo, metalness);
    vec3 spec = specularBRDF(Nview, V, Lv, f0, rough) * saturate(NoL) * shadow * sunCol * 8.0;

    // ambient (gökyüzü)
    float skyL = saturate(lm.y);
    vec3 ambient = getSkyAmbientColor() * (skyL * skyL * 0.92 + 0.08) * ao;
#ifdef DIRECTIONAL_LIGHTMAP
    ambient *= 0.82 + 0.18 * saturate(Nworld.y + 0.5);
#endif

    // blocklight
    float blockL = saturate(lm.x);
    vec3 blockCol = blocklightTint();
    vec3 block = blockCol * pow(blockL, 2.6) * 5.2;

#ifdef HELD_LIGHT
    float held = float(max(heldBlockLightValue, heldBlockLightValue2)) / 15.0;
    if (held > 0.001){
        float d = length(feetPos);
        float at = held * saturate(1.0 - d / 14.0);
        block += blockCol * at * at * 4.5;
    }
#endif

    vec3 diffAlb = albedo * (1.0 - metalness);
    vec3 lit = diffAlb * (direct + ambient + block) + spec;

    // emisyon
    lit += albedo * emission * 9.0;
    // asgari ışık + gece görüşü
    lit += diffAlb * vec3(MIN_LIGHT) * (1.0 + nightVision * 6.0);
    // körlük / karanlık
    lit *= (1.0 - blindness * 0.85);
    lit *= (1.0 - darknessFactor * 0.70);

    return max(lit, 0.0);
}

#endif // LIB_LIGHT_GLSL
