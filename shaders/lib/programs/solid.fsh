// Paylaşılan gövde: opak gbuffer fragment.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/encoding.glsl"

in vec2 texcoord;
in vec2 lmcoord;
in vec4 tint;
in vec3 vNormal;
in vec3 vTangent;
in vec3 vBitangent;
in vec3 vViewPos;
in float vMatID;

/* DRAWBUFFERS:012 */
void main(){
    vec4 albedo = texture(gtexture, texcoord) * tint;
    if (albedo.a < 0.1) discard;

    vec3 normal = normalize(vNormal);
    float smoothness = 0.0, metalness = 0.0, emission = 0.0;
    float mid = vMatID;

#if defined(RESOURCEPACK_NORMALS) && defined(labPBR)
    vec3 nTex = texture(normals, texcoord).xyz;
    nTex.xy = nTex.xy * 2.0 - 1.0;
    if (dot(nTex.xy, nTex.xy) > 0.001){
        nTex.z = sqrt(saturate(1.0 - dot(nTex.xy, nTex.xy)));
        mat3 tbn = mat3(normalize(vTangent), normalize(vBitangent), normal);
        normal = normalize(tbn * nTex);
    }
#endif
#if defined(RESOURCEPACK_SPECULAR) && defined(labPBR)
    vec4 spec = texture(specular, texcoord);
    smoothness = spec.r;
    metalness  = step(0.902, spec.g);
    emission   = spec.a < 1.0 ? spec.a : 0.0;
#endif
    if (matIs(mid, MAT_EMISSIVE)) emission = max(emission, 0.85);

    albedo.rgb = srgbToLinear(albedo.rgb);

    gl_FragData[0] = vec4(albedo.rgb, albedo.a);
    gl_FragData[1] = vec4(encodeNormal(normal), lmcoord);
    gl_FragData[2] = vec4(encodeMatID(mid), smoothness, metalness, emission);
}
