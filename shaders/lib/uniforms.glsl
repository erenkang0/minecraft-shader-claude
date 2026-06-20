#ifndef LIB_UNIFORMS_GLSL
#define LIB_UNIFORMS_GLSL

/* Tüm programların paylaştığı standart OptiFine/Iris uniformları.
   Kullanılmayan uniformlar zararsızdır (sürücü tarafından elenir). */

// --- Matrisler ---
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferPreviousModelView;
uniform mat4 gbufferPreviousProjection;
uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;
uniform mat4 shadowProjection;
uniform mat4 shadowProjectionInverse;

// --- Konum / yön ---
uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform vec3 upPosition;
uniform vec3 skyColor;
uniform vec3 fogColor;

// --- Skaler (float) ---
uniform float frameTimeCounter;
uniform float frameTime;
uniform float rainStrength;
uniform float wetness;
uniform float sunAngle;
uniform float shadowAngle;
uniform float aspectRatio;
uniform float viewWidth;
uniform float viewHeight;
uniform float near;
uniform float far;
uniform float eyeAltitude;
uniform float nightVision;
uniform float blindness;
uniform float darknessFactor;
uniform float screenBrightness;

// --- Tam sayı (int) ---
uniform int worldTime;
uniform int worldDay;
uniform int moonPhase;
uniform int isEyeInWater;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
uniform int frameCounter;
uniform int hideGUI;

uniform ivec2 eyeBrightness;
uniform ivec2 eyeBrightnessSmooth;

// --- Örnekleyiciler (sampler) ---
uniform sampler2D gtexture;     // ana doku atlası
uniform sampler2D lightmap;     // vanilla lightmap (blok/gök)
uniform sampler2D normals;      // labPBR normal haritası
uniform sampler2D specular;     // labPBR specular haritası
uniform sampler2D noisetex;

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex3;
uniform sampler2D colortex4;
uniform sampler2D colortex5;

uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform sampler2D depthtex2;

uniform sampler2D shadowtex0;
uniform sampler2D shadowtex1;
uniform sampler2D shadowcolor0;
uniform sampler2D shadowcolor1;

// Ekran piksel boyutu (sık kullanılır)
#define texelSize (vec2(1.0) / vec2(viewWidth, viewHeight))

#endif // LIB_UNIFORMS_GLSL
