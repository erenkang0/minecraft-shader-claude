#version 330 compatibility
// Tema-tabanlı stilize: renkli GI + cel-shading + kenar çizgisi.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/encoding.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/post/stylize.glsl"

in vec2 texcoord;

/* DRAWBUFFERS:0 */
void main(){
    vec3 color = texture(colortex0, texcoord).rgb;
    float depth = texture(depthtex0, texcoord).r;

    if (depth < 1.0){
        vec3 viewPos = screenToView(vec3(texcoord, depth));
        vec3 normal = decodeNormal(texture(colortex1, texcoord).xy);
        color += coloredGI(texcoord, viewPos, normal, color);
    }

    bool toonOn = false, outlineOn = false;
#ifdef TOON_SHADING_FORCE
    toonOn = true;
#elif defined(TOON_SHADING_AUTO)
    toonOn = (THEME == 8);
#endif
#ifdef EDGE_OUTLINE_FORCE
    outlineOn = true;
#elif defined(EDGE_OUTLINE_AUTO)
    outlineOn = (THEME == 8 || THEME == 9);
#endif

    if (toonOn) color = toonQuantize(color, TOON_LEVELS);
    if (outlineOn && depth < 1.0)
        color = mix(color, color * 0.08, edgeOutline(texcoord, EDGE_OUTLINE_THICKNESS));

    gl_FragData[0] = vec4(color, 1.0);
}
