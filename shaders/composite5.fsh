#version 330 compatibility
// Temporal AA çözümleme. Sonucu colortex0 (final için) ve colortex4 (geçmiş) yazar.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/post/taa.glsl"

in vec2 texcoord;

/* DRAWBUFFERS:04 */
void main(){
    float depth = texture(depthtex0, texcoord).r;
    vec3 color = texture(colortex0, texcoord).rgb;
    vec3 taaColor = applyTAA(color, texcoord, depth);
    gl_FragData[0] = vec4(taaColor, 1.0);
    gl_FragData[1] = vec4(taaColor, 1.0);
}
