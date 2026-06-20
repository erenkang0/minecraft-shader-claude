#version 330 compatibility
// Ekran-uzayı yansımalar (opak pürüzsüz/metalik yüzeyler).
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/encoding.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/util/noise.glsl"
#include "/lib/atmosphere/sky.glsl"
#include "/lib/lighting/brdf.glsl"
#include "/lib/lighting/reflections.glsl"

in vec2 texcoord;

/* DRAWBUFFERS:0 */
void main(){
    vec3 color = texture(colortex0, texcoord).rgb;
    float d0 = texture(depthtex0, texcoord).r;
    float d1 = texture(depthtex1, texcoord).r;

    // gökyüzü ya da önünde saydam (su kendi yansımasını yaptı) -> atla
    if (d0 >= 1.0 || d0 < d1 - 1e-5){ gl_FragData[0] = vec4(color, 1.0); return; }

    vec4 mat = texture(colortex2, texcoord);
    float matID = decodeMatID(mat.r);
    float smoothness = mat.g, metalness = mat.b;
    if (matIs(matID, MAT_PARTICLE) || (smoothness < 0.04 && metalness < 0.5)){
        gl_FragData[0] = vec4(color, 1.0); return;
    }

    vec3 normal = decodeNormal(texture(colortex1, texcoord).xy);
    vec3 viewPos = screenToView(vec3(texcoord, d0));
    vec3 V = normalize(-viewPos);
    float NoV = saturate(dot(normal, V));
    vec3 f0 = mix(vec3(0.04), color, metalness);
    float rough = pow2(1.0 - smoothness);

    vec3 reflDir = reflect(-V, normal);
    vec3 reflWorld = normalize(viewToFeetDir(reflDir));
    vec4 ssr = screenSpaceReflection(viewPos, reflDir, depthtex1, colortex0, ign(gl_FragCoord.xy));

#ifdef SKY_REFLECTION
    vec3 reflection = mix(renderSky(reflWorld), ssr.rgb, ssr.a);
#else
    vec3 reflection = mix(color, ssr.rgb, ssr.a);
#endif

    vec3 F = envFresnel(NoV, f0, rough);
    color = mix(color, reflection, F * smoothness);
    gl_FragData[0] = vec4(color, 1.0);
}
