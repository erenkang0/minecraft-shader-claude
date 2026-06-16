// Paylaşılan gövde: dokusuz temel çizim (çizgi/seçim kutusu). Wrapper include eder.
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/taaJitter.glsl"

out vec4 tint;

void main(){
    tint = gl_Color;
    vec4 clipPos = gl_ProjectionMatrix * gl_ModelViewMatrix * gl_Vertex;
    clipPos.xy += taaJitter() * clipPos.w;
    gl_Position = clipPos;
}
