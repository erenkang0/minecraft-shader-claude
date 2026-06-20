// Paylaşılan gövde: gölge fragment. Renkli gölge için şeffaf nesne rengini shadowcolor0'a yazar.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"

in vec2 texcoord;
in vec4 tint;
in float vMatID;

/* DRAWBUFFERS:0 */
void main(){
    vec4 albedo = texture(gtexture, texcoord) * tint;
    if (albedo.a < 0.1) discard;

#ifdef COLORED_SHADOWS
    gl_FragData[0] = vec4(srgbToLinear(albedo.rgb), albedo.a);
#else
    gl_FragData[0] = vec4(1.0);
#endif
}
