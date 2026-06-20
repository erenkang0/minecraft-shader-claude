#ifndef LIB_AO_GLSL
#define LIB_AO_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/util/noise.glsl"

/* Ekran-uzayı ortam örtüsü (SSAO) — yarım küre çekirdekli. */

float computeSSAO(vec2 uv, vec3 viewPos, vec3 Nview){
#ifndef SSAO
    return 1.0;
#else
    const float radius = 0.7;
    const float bias   = 0.025;
    int N = SSAO_SAMPLES;

    vec2 rnd2 = hash22(gl_FragCoord.xy + float(frameCounter & 255) * 1.37);
    vec3 rvec = normalize(vec3(rnd2 * 2.0 - 1.0, 0.0));
    vec3 tangent = normalize(rvec - Nview * dot(rvec, Nview));
    vec3 bitan   = cross(Nview, tangent);
    mat3 TBN = mat3(tangent, bitan, Nview);

    float occ = 0.0;
    for (int i = 0; i < N; i++){
        float fi = (float(i) + 0.5) / float(N);
        float ang = fi * TAU * float(N) * 0.61803;
        float r = sqrt(fi);
        vec3 h = vec3(cos(ang) * r, sin(ang) * r, sqrt(saturate(1.0 - r * r)));
        vec3 samplePos = viewPos + (TBN * h) * radius * (0.15 + 0.85 * fi);

        vec3 sScreen = viewToScreen(samplePos);
        if (clamp(sScreen.xy, 0.0, 1.0) != sScreen.xy) continue;

        float sd = texture(depthtex0, sScreen.xy).r;
        if (sd >= 1.0) continue;
        vec3 sceneView = screenToView(vec3(sScreen.xy, sd));

        float rangeCheck = smoothstep(0.0, 1.0, radius / (abs(viewPos.z - sceneView.z) + EPS));
        occ += step(samplePos.z + bias, sceneView.z) * rangeCheck;
    }
    return saturate(1.0 - (occ / float(N)) * SSAO_STRENGTH);
#endif
}

#endif // LIB_AO_GLSL
