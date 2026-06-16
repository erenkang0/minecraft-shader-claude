#version 330 compatibility
// Bloom: parlak-geçiş + yatay bulanıklık -> colortex3.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/post/bloom.glsl"

in vec2 texcoord;

/* DRAWBUFFERS:3 */
void main(){
    vec3 b = vec3(0.0);
#ifdef BLOOM
    vec2 dir = vec2(texelSize.x * 2.0, 0.0);
    const float w0 = 0.227027, w1 = 0.1945946, w2 = 0.1216216, w3 = 0.054054, w4 = 0.016216;
    b  = brightPass(texture(colortex0, texcoord).rgb) * w0;
    b += brightPass(texture(colortex0, texcoord + dir * 1.0).rgb) * w1;
    b += brightPass(texture(colortex0, texcoord - dir * 1.0).rgb) * w1;
    b += brightPass(texture(colortex0, texcoord + dir * 2.0).rgb) * w2;
    b += brightPass(texture(colortex0, texcoord - dir * 2.0).rgb) * w2;
    b += brightPass(texture(colortex0, texcoord + dir * 3.0).rgb) * w3;
    b += brightPass(texture(colortex0, texcoord - dir * 3.0).rgb) * w3;
    b += brightPass(texture(colortex0, texcoord + dir * 4.0).rgb) * w4;
    b += brightPass(texture(colortex0, texcoord - dir * 4.0).rgb) * w4;
#endif
    gl_FragData[0] = vec4(b, 1.0);
}
