#ifndef LIB_SPACE_GLSL
#define LIB_SPACE_GLSL
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"

/* Ekran <-> görünüm (view) <-> ayak (feet/scene) <-> dünya uzayı dönüşümleri. */

float linearizeDepth(float d){ return (near * far) / (d * (near - far) + far); }

vec3 screenToView(vec3 sp){
    vec3 ndc = sp * 2.0 - 1.0;
    vec4 v = gbufferProjectionInverse * vec4(ndc, 1.0);
    return v.xyz / v.w;
}
vec3 screenToView(vec2 uv, float depth){ return screenToView(vec3(uv, depth)); }

vec3 viewToScreen(vec3 vp){
    vec4 c = gbufferProjection * vec4(vp, 1.0);
    return (c.xyz / c.w) * 0.5 + 0.5;
}

// "feet": kamera merkezli sahne uzayı (Minecraft "player space")
vec3 viewToFeet(vec3 vp){ return (gbufferModelViewInverse * vec4(vp, 1.0)).xyz; }
vec3 feetToView(vec3 fp){ return (gbufferModelView * vec4(fp, 1.0)).xyz; }
vec3 viewToWorld(vec3 vp){ return viewToFeet(vp) + cameraPosition; }
vec3 worldToView(vec3 wp){ return feetToView(wp - cameraPosition); }

// Yön (translation'sız) dönüşümleri
vec3 viewToFeetDir(vec3 v){ return mat3(gbufferModelViewInverse) * v; }
vec3 feetToViewDir(vec3 v){ return mat3(gbufferModelView) * v; }

// Bu kareki feet konumunu önceki karenin ekran uzayına yansıt (TAA / motion blur)
vec3 feetToPrevScreen(vec3 fp){
    vec3 worldPos   = fp + cameraPosition;
    vec3 prevFeet   = worldPos - previousCameraPosition;
    vec4 prevView   = gbufferPreviousModelView * vec4(prevFeet, 1.0);
    vec4 prevClip   = gbufferPreviousProjection * prevView;
    return (prevClip.xyz / prevClip.w) * 0.5 + 0.5;
}

vec3 getViewPos(vec2 uv, float depth){ return screenToView(vec3(uv, depth)); }

#endif // LIB_SPACE_GLSL
