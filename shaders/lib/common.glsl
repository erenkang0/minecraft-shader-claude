#ifndef LIB_COMMON_GLSL
#define LIB_COMMON_GLSL

/* Ortak sabitler, küçük matematik yardımcıları ve materyal kimlikleri. */

const float PI    = 3.14159265359;
const float TAU   = 6.28318530718;
const float HPI   = 1.57079632679;
const float rPI   = 0.31830988618;   // 1/PI
const float PHI   = 1.61803398875;
const float EPS   = 1e-6;

// --- Kısa yardımcılar ---
#define saturate(x) clamp(x, 0.0, 1.0)
#define rcp(x)      (1.0 / (x))

float max0(float x){ return max(x, 0.0); }
vec2  max0(vec2 x){ return max(x, vec2(0.0)); }
vec3  max0(vec3 x){ return max(x, vec3(0.0)); }
float min1(float x){ return min(x, 1.0); }
float pow2(float x){ return x * x; }
vec3  pow2(vec3 x){ return x * x; }
float pow3(float x){ return x * x * x; }
float pow4(float x){ float x2 = x * x; return x2 * x2; }
float pow5(float x){ float x2 = x * x; return x2 * x2 * x; }
float lengthSq(vec2 v){ return dot(v, v); }
float lengthSq(vec3 v){ return dot(v, v); }
float remap(float x, float a, float b){ return saturate((x - a) / (b - a)); }
float maxOf(vec3 v){ return max(v.x, max(v.y, v.z)); }
float minOf(vec3 v){ return min(v.x, min(v.y, v.z)); }

// Rec.709 lüminans
float luma(vec3 c){ return dot(c, vec3(0.2125, 0.7154, 0.0721)); }

// sRGB <-> lineer (hızlı yaklaşık)
vec3 srgbToLinear(vec3 c){ return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
vec3 linearToSrgb(vec3 c){ return max(1.055 * pow(max(c, 0.0), vec3(0.41666)) - 0.055, 0.0); }

// --- Materyal kimlikleri (colortex2.r) ---
#define MAT_DEFAULT   0.0
#define MAT_WATER     1.0
#define MAT_GLASS     2.0
#define MAT_EMISSIVE  3.0
#define MAT_FOLIAGE   4.0
#define MAT_METAL     5.0
#define MAT_HAND      6.0
#define MAT_PARTICLE  7.0
#define MAT_SSS       8.0   // subsurface (yaprak/cam dışı geçirgen)

bool matIs(float id, float target){ return abs(id - target) < 0.5; }

#endif // LIB_COMMON_GLSL
