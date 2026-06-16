// Paylaşılan gövde: su / saydam (cam, buz) ileri çizim. Wrapper include eder.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/taaJitter.glsl"

in vec4 mc_Entity;

out vec2 texcoord;
out vec2 lmcoord;
out vec4 tint;
out vec3 vViewPos;
out vec3 vWorldPos;
out vec3 vNormal;
out float vMatID;

void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vec2 lm = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    lmcoord = clamp((lm - 0.03125) / 0.9375, 0.0, 1.0);
    tint = gl_Color;
    vNormal = normalize(gl_NormalMatrix * gl_Normal);

    float id = mc_Entity.x;
    vMatID = (id == 10002.0) ? MAT_WATER : MAT_GLASS;

    vec4 vp = gl_ModelViewMatrix * gl_Vertex;
    vViewPos = vp.xyz;
    vWorldPos = (gbufferModelViewInverse * vp).xyz + cameraPosition;

    vec4 cp = gl_ProjectionMatrix * vp;
    cp.xy += taaJitter() * cp.w;
    gl_Position = cp;
}
