// Paylaşılan gövde: dokulu ileri çizim fragment. Basit lm aydınlatması; deferred atlar.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/encoding.glsl"
#include "/lib/atmosphere/sky.glsl"

in vec2 texcoord;
in vec2 lmcoord;
in vec4 tint;

/* DRAWBUFFERS:012 */
void main(){
    vec4 albedo = texture(gtexture, texcoord) * tint;
    if (albedo.a < 0.1) discard;
    albedo.rgb = srgbToLinear(albedo.rgb);

    vec3 ambient = getSkyAmbientColor() * (lmcoord.y * lmcoord.y * 0.92 + 0.08);
    vec3 block = vec3(1.0, 0.83, 0.66) * pow(lmcoord.x, 2.6) * 5.2;
    vec3 col = albedo.rgb * (ambient + block + vec3(MIN_LIGHT));

    gl_FragData[0] = vec4(col, albedo.a);
    gl_FragData[1] = vec4(encodeNormal(vec3(0.0, 1.0, 0.0)), lmcoord);
    gl_FragData[2] = vec4(encodeMatID(MAT_PARTICLE), 0.0, 0.0, 0.0);
}
