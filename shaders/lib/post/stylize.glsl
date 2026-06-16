#ifndef LIB_STYLIZE_GLSL
#define LIB_STYLIZE_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/util/encoding.glsl"
#include "/lib/color/colorConvert.glsl"

/* Tema-tabanlı stilize: kenar çizgisi, cel-shading, renkli GI (ekran-uzayı). */

// Sobel benzeri kenar (derinlik + normal farkı)
float edgeOutline(vec2 uv, float thickness){
    vec2 t = texelSize * thickness;
    float dc = linearizeDepth(texture(depthtex0, uv).r);
    float de = 0.0;
    vec3 nc = decodeNormal(texture(colortex1, uv).xy);
    float ne = 0.0;
    vec2 offs[4] = vec2[4](vec2(t.x,0), vec2(-t.x,0), vec2(0,t.y), vec2(0,-t.y));
    for (int i = 0; i < 4; i++){
        float d = linearizeDepth(texture(depthtex0, uv + offs[i]).r);
        de += abs(dc - d);
        vec3 n = decodeNormal(texture(colortex1, uv + offs[i]).xy);
        ne += 1.0 - saturate(dot(nc, n));
    }
    float edge = saturate(de / max(dc, 1.0) * 6.0) + saturate(ne * 1.2);
    return saturate(edge);
}

// Luma'yı basamaklara böler, renk tonunu korur (cel-shading)
vec3 toonQuantize(vec3 color, int levels){
    vec3 hsv = rgb2hsv(color);
    hsv.z = floor(hsv.z * float(levels) + 0.5) / float(levels);
    return hsv2rgb(hsv);
}

// Ekran-uzayı renk sızması (ucuz GI)
vec3 coloredGI(vec2 uv, vec3 viewPos, vec3 Nview, vec3 sceneColor){
#ifndef COLORED_GI
    return vec3(0.0);
#else
    if (viewPos.z < -far * 0.9) return vec3(0.0);
    vec3 bounce = vec3(0.0);
    float total = 0.0;
    float rot = hash12(gl_FragCoord.xy + float(frameCounter & 63)) * TAU;
    float c = cos(rot), s = sin(rot);
    mat2 rm = mat2(c, -s, s, c);
    float radius = 0.06;
    for (int i = 0; i < 8; i++){
        float fi = (float(i) + 0.5) / 8.0;
        vec2 o = rm * vec2(cos(fi * TAU), sin(fi * TAU)) * radius * sqrt(fi);
        vec2 suv = uv + o;
        if (clamp(suv, 0.0, 1.0) != suv) continue;
        float sd = texture(depthtex0, suv).r;
        if (sd >= 1.0) continue;
        vec3 sView = screenToView(vec3(suv, sd));
        vec3 diff = sView - viewPos;
        float dl = length(diff);
        float wN = saturate(dot(Nview, diff / (dl + EPS)));
        float wD = exp(-dl * 0.6);
        vec3 sCol = texture(colortex0, suv).rgb;
        bounce += sCol * wN * wD;
        total += 1.0;
    }
    return bounce / max(total, 1.0) * 0.35;
#endif
}

#endif // LIB_STYLIZE_GLSL
