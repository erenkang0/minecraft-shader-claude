// Paylaşılan gövde: dokulu ileri çizim (parçacık/hava/ışın). Wrapper include eder.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/taaJitter.glsl"

out vec2 texcoord;
out vec2 lmcoord;
out vec4 tint;

void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vec2 lm = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    lmcoord = clamp((lm - 0.03125) / 0.9375, 0.0, 1.0);
    tint = gl_Color;

    vec4 clipPos = gl_ProjectionMatrix * gl_ModelViewMatrix * gl_Vertex;
    clipPos.xy += taaJitter() * clipPos.w;
    gl_Position = clipPos;
}
