// Paylaşılan gövde: gölge haritası çizimi (distortion uygulanır).
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"

#define SHADOW_DISTORT 0.85
float shadowDistortFactor(vec2 xy){ return 1.0 - SHADOW_DISTORT + length(xy) * SHADOW_DISTORT; }

in vec4 mc_Entity;

out vec2 texcoord;
out vec4 tint;
out float vMatID;

void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    tint = gl_Color;
    float id = mc_Entity.x;
    vMatID = (id == 10002.0) ? MAT_WATER : ((id == 10000.0) ? MAT_FOLIAGE : MAT_DEFAULT);

    vec4 pos = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
    pos.xy /= shadowDistortFactor(pos.xy);
    gl_Position = pos;
}
