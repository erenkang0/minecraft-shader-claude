#ifndef LIB_REFLECTIONS_GLSL
#define LIB_REFLECTIONS_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"

/* Ekran-uzayı yansıma ışın yürüyüşü (view-space, ikili daraltma ile). */

vec4 screenSpaceReflection(vec3 viewPos, vec3 reflDir, sampler2D depthTex, sampler2D colorTex, float jitter){
#ifndef SSR
    return vec4(0.0);
#else
    const int STEPS = SSR_SAMPLES;
    const float thickness = 0.7;
    vec3 pos = viewPos;
    float stepLen = 0.5;
    for (int i = 0; i < STEPS; i++){
        pos += reflDir * stepLen * (i == 0 ? (0.5 + jitter * 0.9) : 1.0);
        stepLen *= 1.22;
        vec3 sp = viewToScreen(pos);
        if (clamp(sp.xy, 0.0, 1.0) != sp.xy) break;
        float sd = texture(depthTex, sp.xy).r;
        if (sd >= 1.0) continue;
        vec3 scenePos = screenToView(vec3(sp.xy, sd));
        float dz = scenePos.z - pos.z;
        if (dz > 0.0 && dz < thickness){
            vec3 a = pos - reflDir * stepLen, b = pos;
            for (int j = 0; j < 4; j++){
                vec3 m = (a + b) * 0.5;
                vec3 msp = viewToScreen(m);
                vec3 ms = screenToView(vec3(msp.xy, texture(depthTex, msp.xy).r));
                if (ms.z - m.z > 0.0) b = m; else a = m;
            }
            vec3 fsp = viewToScreen(b);
            vec2 e = abs(fsp.xy * 2.0 - 1.0);
            float edge = 1.0 - smoothstep(0.75, 1.0, max(e.x, e.y));
            return vec4(texture(colorTex, fsp.xy).rgb, edge);
        }
    }
    return vec4(0.0);
#endif
}

#endif // LIB_REFLECTIONS_GLSL
