#ifndef LIB_THEMES_GLSL
#define LIB_THEMES_GLSL
#include "/lib/common.glsl"
#include "/lib/color/colorConvert.glsl"

/* ============================================================================
   TEMA SİSTEMİ — her tema renk + atmosfer + efekt parametreleri taşır.
   Atmosfer skyTint/fogTint kullanır; composite bloomMul kullanır;
   final grade + chromatic + grain + vignette uygular.
   ========================================================================== */

struct ThemeParams {
    vec3  tint;          // genel çarpan tint
    float saturation;    // doygunluk çarpanı
    float contrast;      // kontrast çarpanı
    float vibrance;      // akıllı doygunluk (ek)
    float exposure;      // tonemap öncesi pozlama çarpanı
    vec3  shadowTint;    // gölge tonlaması
    vec3  highlightTint; // highlight tonlaması
    vec3  fogTint;       // sis/atmosfer çarpanı
    vec3  skyTint;       // gökyüzü çarpanı
    float bloomMul;      // bloom gücü çarpanı
    float vignette;      // vinyet gücü
    float chromatic;     // kromatik sapma çarpanı
    float grain;         // film greni çarpanı
    bool  toon;          // cel-shading zorla
    bool  outline;       // kenar çizgisi zorla
};

ThemeParams makeTheme(){
    ThemeParams p;
    p.tint = vec3(1.0); p.saturation = 1.0; p.contrast = 1.0; p.vibrance = 0.0;
    p.exposure = 1.0; p.shadowTint = vec3(0.0); p.highlightTint = vec3(1.0);
    p.fogTint = vec3(1.0); p.skyTint = vec3(1.0); p.bloomMul = 1.0;
    p.vignette = 0.25; p.chromatic = 0.0; p.grain = 0.0; p.toon = false; p.outline = false;
    return p;
}

ThemeParams getTheme(int t){
    ThemeParams p = makeTheme();

    if (t == 1) {           // Canlı / Vivid
        p.saturation = 1.18; p.vibrance = 0.30; p.contrast = 1.06; p.exposure = 1.05;
        p.bloomMul = 1.30; p.skyTint = vec3(0.95, 1.00, 1.10); p.fogTint = vec3(1.00, 1.02, 1.06);
        p.vignette = 0.20;
    } else if (t == 2) {    // Sinematik / Cinematic
        p.saturation = 0.95; p.contrast = 1.12;
        p.shadowTint = vec3(0.00, 0.03, 0.06); p.highlightTint = vec3(1.06, 1.00, 0.92);
        p.fogTint = vec3(0.96, 0.98, 1.05); p.bloomMul = 1.10;
        p.vignette = 0.50; p.chromatic = 1.0; p.grain = 1.0;
    } else if (t == 3) {    // Fantastik / Fantasy
        p.tint = vec3(1.03, 0.98, 1.06); p.saturation = 1.15; p.vibrance = 0.40;
        p.shadowTint = vec3(0.05, 0.00, 0.07); p.highlightTint = vec3(1.05, 1.00, 0.85);
        p.skyTint = vec3(1.05, 0.98, 1.12); p.fogTint = vec3(1.06, 1.00, 1.14);
        p.bloomMul = 1.60; p.vignette = 0.25;
    } else if (t == 4) {    // Korku / Horror
        p.saturation = 0.58; p.contrast = 1.16; p.exposure = 0.85; p.tint = vec3(0.94, 0.97, 1.02);
        p.shadowTint = vec3(0.00, 0.00, 0.03); p.fogTint = vec3(0.70, 0.78, 0.86);
        p.skyTint = vec3(0.58, 0.64, 0.72); p.bloomMul = 0.55;
        p.vignette = 0.95; p.chromatic = 1.25; p.grain = 1.6;
    } else if (t == 5) {    // Altın Saat / Golden Hour
        p.tint = vec3(1.08, 1.00, 0.88); p.saturation = 1.08; p.contrast = 1.04;
        p.shadowTint = vec3(0.04, 0.02, 0.00); p.highlightTint = vec3(1.10, 1.00, 0.80);
        p.fogTint = vec3(1.15, 1.02, 0.85); p.skyTint = vec3(1.15, 1.00, 0.85);
        p.bloomMul = 1.40; p.vignette = 0.30;
    } else if (t == 6) {    // Kış / Cold
        p.tint = vec3(0.92, 0.97, 1.08); p.saturation = 0.92; p.contrast = 1.05;
        p.highlightTint = vec3(0.96, 1.00, 1.06);
        p.fogTint = vec3(0.92, 0.97, 1.12); p.skyTint = vec3(0.90, 0.96, 1.14);
        p.bloomMul = 1.10; p.vignette = 0.35;
    } else if (t == 7) {    // Vaporwave
        p.tint = vec3(1.08, 0.92, 1.12); p.saturation = 1.32; p.vibrance = 0.40; p.contrast = 1.08;
        p.shadowTint = vec3(0.08, 0.00, 0.10); p.highlightTint = vec3(0.85, 1.05, 1.12);
        p.skyTint = vec3(1.12, 0.90, 1.18); p.fogTint = vec3(1.10, 0.92, 1.16);
        p.bloomMul = 1.80; p.vignette = 0.30; p.chromatic = 2.0; p.grain = 0.5;
    } else if (t == 8) {    // Anime / Toon
        p.saturation = 1.25; p.vibrance = 0.30; p.contrast = 1.10; p.bloomMul = 1.20;
        p.skyTint = vec3(1.00, 1.02, 1.10); p.fogTint = vec3(1.02, 1.02, 1.06);
        p.vignette = 0.20; p.toon = true; p.outline = true;
    } else if (t == 9) {    // Apokaliptik / Apocalyptic
        p.tint = vec3(1.06, 0.98, 0.82); p.saturation = 0.50; p.contrast = 1.12; p.exposure = 0.95;
        p.fogTint = vec3(1.06, 0.95, 0.76); p.skyTint = vec3(1.00, 0.92, 0.76);
        p.bloomMul = 0.80; p.vignette = 0.60; p.chromatic = 0.8; p.grain = 1.5; p.outline = true;
    } else if (t == 10) {   // Rüya / Pastel
        p.saturation = 0.95; p.contrast = 0.92; p.exposure = 1.08; p.tint = vec3(1.04, 1.00, 1.05);
        p.highlightTint = vec3(1.05, 1.01, 1.05);
        p.fogTint = vec3(1.06, 1.02, 1.07); p.skyTint = vec3(1.06, 1.02, 1.09);
        p.bloomMul = 1.75; p.vignette = 0.15;
    } else if (t == 11) {   // Gece Doğası / Night Nature
        p.tint = vec3(0.95, 0.98, 1.08); p.saturation = 1.05; p.contrast = 1.05;
        p.shadowTint = vec3(0.00, 0.01, 0.05);
        p.fogTint = vec3(0.85, 0.92, 1.12); p.skyTint = vec3(0.84, 0.94, 1.20);
        p.bloomMul = 1.30; p.vignette = 0.35;
    }
    // t == 0 (Dengeli) -> varsayılanlar
    return p;
}

// Tonemap SONRASI (LDR) tema renk derecelendirmesi. exposure çağıran tarafta uygulanır.
vec3 applyThemeGrade(vec3 c, ThemeParams p, float strength){
    vec3 g = c;
    // gölge/highlight tonlama
    g = mix(g, splitTone(g, vec3(1.0) + p.shadowTint, p.highlightTint), strength);
    // genel tint
    g *= mix(vec3(1.0), p.tint, strength);
    // doygunluk + vibrance + kontrast
    g = applySaturation(g, mix(1.0, p.saturation, strength));
    g = applyVibrance(g, p.vibrance * strength);
    g = mix(g, applyContrast(g, p.contrast), strength);
    return max(g, 0.0);
}

#endif // LIB_THEMES_GLSL
