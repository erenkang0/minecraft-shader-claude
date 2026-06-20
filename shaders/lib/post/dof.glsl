#ifndef LIB_DOF_GLSL
#define LIB_DOF_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"

/* Basit dairesel-bokeh alan derinliği. Odak = ekran merkezi derinliği. */

vec3 applyDOF(vec3 color, vec2 uv, float depth){
#ifndef DOF
    return color;
#else
    if (depth >= 1.0) return color;
    float focus = linearizeDepth(texture(depthtex1, vec2(0.5)).r);
    float dist  = linearizeDepth(depth);
    float coc = saturate(abs(dist - focus) / max(dist, 1.0)) * DOF_STRENGTH;
    float radius = coc * 0.012;
    if (radius < texelSize.x) return color;

    vec3 sum = color; float w = 1.0;
    for (int i = 0; i < 16; i++){
        float a = float(i) * 2.3998;                       // altın açı
        float rr = sqrt((float(i) + 0.5) / 16.0) * radius;
        vec2 o = vec2(cos(a), sin(a)) * rr * vec2(1.0, aspectRatio);
        sum += texture(colortex0, uv + o).rgb;
        w += 1.0;
    }
    return sum / w;
#endif
}

#endif // LIB_DOF_GLSL
