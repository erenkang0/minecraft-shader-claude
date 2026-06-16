#ifndef LIB_SKY_GLSL
#define LIB_SKY_GLSL
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/util/noise.glsl"
#include "/lib/color/themes.glsl"

/* Atmosferik gökyüzü, güneş/ay, yıldız ve aurora. Tüm yönler feet (dünya) uzayında. */

vec3 worldSunDir(){   return normalize(viewToFeetDir(sunPosition)); }
vec3 worldMoonDir(){  return normalize(viewToFeetDir(moonPosition)); }
vec3 worldLightDir(){ return normalize(viewToFeetDir(shadowLightPosition)); }

float sunHeight(){ return worldSunDir().y; }
float dayFactor(){ return smoothstep(-0.10, 0.12, sunHeight()); }   // 1=gündüz 0=gece
float nightFactor(){ return 1.0 - dayFactor(); }
float sunsetFactor(){ float h = sunHeight(); return saturate(1.0 - abs(h) / 0.28) * smoothstep(-0.16, 0.04, h); }

// Doğrudan ışık rengi (güneş gündüz, ay gece)
vec3 getSunlightColor(){
    vec3 noon = vec3(1.00, 0.98, 0.95);
    vec3 set  = vec3(1.00, 0.55, 0.28);
    vec3 moon = vec3(0.34, 0.46, 0.78);
    vec3 dayCol = mix(set, noon, smoothstep(0.04, 0.30, sunHeight()));
    vec3 col = mix(moon, dayCol, dayFactor());
    col = mix(col, vec3(luma(col)) * vec3(0.82, 0.86, 0.96), rainStrength * 0.6);
    return col;
}

// Gökyüzü ortam (ambient) rengi
vec3 getSkyAmbientColor(){
    vec3 dayA = vec3(0.42, 0.58, 0.86);
    vec3 nightA = vec3(0.045, 0.065, 0.13);
    vec3 a = mix(nightA, dayA, dayFactor());
    a = mix(a, vec3(luma(a)) * vec3(0.9, 0.92, 1.0), rainStrength * 0.5);
    return a * AMBIENT_BRIGHTNESS;
}

// Ana gökyüzü gradyanı
vec3 getSkyColor(vec3 dir){
    float d  = dayFactor();
    float up = saturate(dir.y * 0.5 + 0.5);
    float horizon = pow(1.0 - saturate(dir.y), 3.0);

    vec3 dayZenith    = vec3(0.16, 0.40, 0.86);
    vec3 dayHorizon   = vec3(0.66, 0.78, 0.92);
    vec3 nightZenith  = vec3(0.006, 0.012, 0.035);
    vec3 nightHorizon = vec3(0.020, 0.035, 0.080);

    vec3 zenith   = mix(nightZenith, dayZenith, d);
    vec3 horizonC = mix(nightHorizon, dayHorizon, d);
    vec3 sky = mix(horizonC, zenith, pow(up, 0.6));

    // gün doğumu/batımı sıcak tonu güneş azimutunda
    float sun = saturate(dot(dir, worldSunDir()));
    sky = mix(sky, vec3(1.0, 0.45, 0.18), sunsetFactor() * pow(sun, 2.0) * horizon * 1.4);

    // yağmurda griye kay
    sky = mix(sky, mix(fogColor, vec3(luma(fogColor)), 0.3), rainStrength * 0.7);

    sky *= getTheme(THEME).skyTint;
    return max(sky, 0.0);
}

// Güneş & ay diskleri + parıltı
vec3 getSunMoon(vec3 dir){
    vec3 res = vec3(0.0);
    float sunD  = saturate(dot(dir, worldSunDir()));
    float moonD = saturate(dot(dir, worldMoonDir()));
    res += getSunlightColor() * pow(sunD, 1500.0) * 12.0 * dayFactor();   // güneş diski
    res += getSunlightColor() * pow(sunD, 6.0)    * 0.10 * dayFactor();   // parıltı
    res += vec3(0.65, 0.72, 1.0) * pow(moonD, 2500.0) * 5.0 * nightFactor(); // ay diski
    res += vec3(0.30, 0.40, 0.70) * pow(moonD, 5.0) * 0.04 * nightFactor(); // ay halesi
    return res * (1.0 - rainStrength * 0.85);
}

// Yıldızlar
vec3 getStars(vec3 dir){
#ifdef STARS
    float nf = nightFactor() * saturate(dir.y * 1.4);
    if (nf <= 0.001) return vec3(0.0);
    vec2 uv = dir.xz / (abs(dir.y) + 0.35) * 48.0;
    vec2 id = floor(uv);
    vec2 gv = fract(uv) - 0.5;
    float h = hash12(id);
    vec2 off = (hash22(id) - 0.5) * 0.7;
    float star = smoothstep(0.07, 0.0, length(gv - off)) * step(0.90, h);
    float tw = 0.6 + 0.4 * sin(frameTimeCounter * 2.5 + h * 60.0);
    return vec3(0.85, 0.9, 1.0) * star * tw * nf * (1.0 - rainStrength);
#else
    return vec3(0.0);
#endif
}

// Aurora (kutup ışıkları)
vec3 getAurora(vec3 dir){
#ifdef AURORA
    float nf = nightFactor();
    if (nf <= 0.02 || dir.y < 0.06) return vec3(0.0);
    vec2 p = dir.xz / (dir.y + 0.30) * 2.2;
    float band = 0.0;
    for (int i = 0; i < 3; i++){
        float fi = float(i);
        float w = sin(p.x * 1.4 + frameTimeCounter * 0.25 + fi * 1.7)
                + 0.4 * sin(p.x * 3.1 - frameTimeCounter * 0.18 + fi);
        band += smoothstep(0.45, 0.0, abs(p.y - w * 0.5 - fi * 0.5));
    }
    vec3 col = mix(vec3(0.10, 0.95, 0.55), vec3(0.35, 0.45, 1.0),
                   fract(p.y * 0.3 + frameTimeCounter * 0.05));
    return col * band * saturate(dir.y) * nf * (1.0 - rainStrength) * 0.22;
#else
    return vec3(0.0);
#endif
}

// Tüm gökyüzü (bulutsuz) — yansımalar da kullanır
vec3 renderSky(vec3 dir){
    return getSkyColor(dir) + getSunMoon(dir) + getStars(dir) + getAurora(dir);
}

#endif // LIB_SKY_GLSL
