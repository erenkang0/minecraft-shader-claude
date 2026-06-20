// Paylaşılan gövde: dokusuz temel çizim fragment.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/encoding.glsl"

in vec4 tint;

/* DRAWBUFFERS:012 */
void main(){
    vec3 col = srgbToLinear(tint.rgb);
    gl_FragData[0] = vec4(col, tint.a);
    gl_FragData[1] = vec4(encodeNormal(vec3(0.0, 1.0, 0.0)), 0.0, 1.0);
    gl_FragData[2] = vec4(encodeMatID(MAT_PARTICLE), 0.0, 0.0, 0.0);
}
