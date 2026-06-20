// Paylaşılan gövde: opak gbuffer (terrain/entity/block/hand). Wrapper #version + include eder.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/taaJitter.glsl"

in vec4 mc_Entity;
in vec4 at_tangent;

out vec2 texcoord;
out vec2 lmcoord;
out vec4 tint;
out vec3 vNormal;
out vec3 vTangent;
out vec3 vBitangent;
out vec3 vViewPos;
out float vMatID;

void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vec2 lm = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    lmcoord = clamp((lm - 0.03125) / 0.9375, 0.0, 1.0);
    tint = gl_Color;

    vNormal    = normalize(gl_NormalMatrix * gl_Normal);
    vTangent   = normalize(gl_NormalMatrix * at_tangent.xyz);
    vBitangent = normalize(cross(vTangent, vNormal) * sign(at_tangent.w));

    float id = mc_Entity.x;
    vMatID = MAT_DEFAULT;
    if (id == 10000.0)      vMatID = MAT_FOLIAGE;
    else if (id == 10001.0) vMatID = MAT_EMISSIVE;
#ifdef PROGRAM_HAND
    vMatID = MAT_HAND;
#endif

    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    vViewPos = viewPos.xyz;
    vec4 clipPos = gl_ProjectionMatrix * viewPos;
    clipPos.xy += taaJitter() * clipPos.w;
    gl_Position = clipPos;
}
