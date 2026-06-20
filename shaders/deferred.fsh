#version 330 compatibility
// PBR aydınlatma (opak) + gökyüzü + bulutlar.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/encoding.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/atmosphere/sky.glsl"
#include "/lib/atmosphere/clouds.glsl"
#include "/lib/lighting/ao.glsl"
#include "/lib/lighting/light.glsl"

in vec2 texcoord;

/* DRAWBUFFERS:0 */
void main(){
    float depth = texture(depthtex0, texcoord).r;
    vec3 viewPos = screenToView(vec3(texcoord, depth));
    vec3 feet = viewToFeet(viewPos);
    vec3 worldDir = normalize(feet);

    // Gökyüzü
    if (depth >= 1.0){
        vec3 sky = renderSky(worldDir);
        vec4 cl = getClouds(worldDir);
        sky = mix(sky, cl.rgb, cl.a);
        gl_FragData[0] = vec4(sky, 1.0);
        return;
    }

    vec3 albedo = texture(colortex0, texcoord).rgb;
    vec4 mat = texture(colortex2, texcoord);
    float matID = decodeMatID(mat.r);

    // İleri-aydınlatılmış parçacık/temel: olduğu gibi bırak
    if (matIs(matID, MAT_PARTICLE)){
        gl_FragData[0] = vec4(albedo, 1.0);
        return;
    }

    vec4 nd = texture(colortex1, texcoord);
    vec3 normal = decodeNormal(nd.xy);
    vec2 lm = nd.zw;
    float smoothness = mat.g, metalness = mat.b, emission = mat.a;

    float ao = computeSSAO(texcoord, viewPos, normal);
    vec3 color = calculateLighting(albedo, normal, lm, matID, smoothness, metalness, emission, viewPos, ao);

    gl_FragData[0] = vec4(color, 1.0);
}
