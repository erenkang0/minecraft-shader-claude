// Paylaşılan gövde: su/saydam fragment — kırılma + yansıma + güneş parlaması + su sisi.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/atmosphere/sky.glsl"
#include "/lib/lighting/brdf.glsl"
#include "/lib/lighting/reflections.glsl"
#include "/lib/water/waves.glsl"
#include "/lib/water/waterFog.glsl"

in vec2 texcoord;
in vec2 lmcoord;
in vec4 tint;
in vec3 vViewPos;
in vec3 vWorldPos;
in vec3 vNormal;
in float vMatID;

/* DRAWBUFFERS:0 */
void main(){
    vec2 uv = gl_FragCoord.xy * texelSize;
    vec4 albedo = texture(gtexture, texcoord) * tint;
    if (albedo.a < 0.05) discard;
    albedo.rgb = srgbToLinear(albedo.rgb);

    vec3 viewPos = vViewPos;
    vec3 V = normalize(-viewPos);
    vec3 Ngeom = normalize(vNormal);
    vec3 N = Ngeom;
    vec3 NworldGeom = normalize(viewToFeetDir(Ngeom));
    bool isWater = matIs(vMatID, MAT_WATER);

    if (isWater && abs(NworldGeom.y) > 0.7){
        vec3 worldN = normalize(waterNormal(vWorldPos.xz));
        N = normalize(feetToViewDir(worldN));
    }
    vec3 Nworld = normalize(viewToFeetDir(N));
    float NoV = saturate(dot(N, V));

    float f0 = isWater ? 0.02 : 0.04;
    float fres = clamp(f0 + (1.0 - f0) * pow5(1.0 - NoV), 0.02, 0.96);

    // --- kırılma (arkadaki sahne) ---
    float opaqueDepth = texture(depthtex1, uv).r;
    vec3 opaqueView = screenToView(vec3(uv, opaqueDepth));
    float waterDist = distance(viewPos, opaqueView);

    vec2 refrOffset = vec2(0.0);
#ifdef REFRACTION
    refrOffset = (N.xy - Ngeom.xy) * 0.10;
#endif
    vec3 behind = texture(colortex0, clamp(uv + refrOffset, 0.0, 1.0)).rgb;

    vec3 refr;
    if (isWater){
        refr = applyWaterFog(behind, waterDist);
#ifdef WATER_CAUSTICS
        refr *= mix(1.0, waterCaustics(vWorldPos.xz + Nworld.xz * 1.5), 0.5);
#endif
    } else {
        refr = mix(behind, behind * albedo.rgb * 2.0, albedo.a);
    }

    // --- yansıma ---
    vec3 reflDir = reflect(-V, N);
    vec3 reflWorld = normalize(viewToFeetDir(reflDir));
    vec3 skyRefl = renderSky(reflWorld);
    vec4 ssr = screenSpaceReflection(viewPos, reflDir, depthtex1, colortex0, ign(gl_FragCoord.xy));
#ifdef SKY_REFLECTION
    vec3 reflection = mix(skyRefl, ssr.rgb, ssr.a);
#else
    vec3 reflection = mix(refr, ssr.rgb, ssr.a);
#endif

    // --- güneş parlaması ---
    vec3 Lv = normalize(shadowLightPosition);
    float NoLw = saturate(dot(Nworld, worldLightDir()));
    vec3 spec = specularBRDF(N, V, Lv, vec3(f0), isWater ? 0.02 : 0.06) * NoLw * getSunlightColor() * 40.0;

    vec3 color = mix(refr, reflection, fres) + spec;
    gl_FragData[0] = vec4(color, 1.0);
}
