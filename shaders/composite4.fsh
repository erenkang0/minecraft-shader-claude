#version 330 compatibility
// Bloom: dikey bulanıklık (colortex3 -> colortex5).
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/post/bloom.glsl"

in vec2 texcoord;

/* DRAWBUFFERS:5 */
void main(){
    vec3 b = vec3(0.0);
#ifdef BLOOM
    b = blurAxis(colortex3, texcoord, vec2(0.0, texelSize.y * 2.0));
#endif
    gl_FragData[0] = vec4(b, 1.0);
}
