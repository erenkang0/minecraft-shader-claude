#ifndef LIB_SETTINGS_GLSL
#define LIB_SETTINGS_GLSL

/* ============================================================================
   PRIZMA SHADERS — AYARLAR / SETTINGS
   ----------------------------------------------------------------------------
   Buradaki her seçenek oyun içi menüden de değiştirilebilir.
   Each option here is also editable from the in-game shader options menu.
   Biçim / format:  #define NAME default   // [izinli değerler / allowed values]
   Kapalı bir toggle "//#define" ile başlar (GUI'de kapalı görünür).
   ========================================================================== */


/* ===================== TEMA / THEME ======================================= */
// Dünyanın genel ruh hali: renk derecelendirme + atmosfer tonu + stil efektleri.
//  0 Dengeli       1 Canlı         2 Sinematik     3 Fantastik
//  4 Korku         5 Altın Saat    6 Kış/Soğuk     7 Vaporwave
//  8 Anime/Toon    9 Apokaliptik  10 Rüya/Pastel  11 Gece Doğası
#define THEME 0                 // [0 1 2 3 4 5 6 7 8 9 10 11]
#define THEME_STRENGTH 1.0      // [0.25 0.5 0.75 1.0] Tema etkisinin gücü


/* ===================== AYDINLATMA / LIGHTING ============================== */
#define SSAO                    // Ekran-uzayı ortam örtüsü (temas gölgeleri)
#define SSAO_SAMPLES 8          // [4 6 8 12 16]
#define SSAO_STRENGTH 1.0       // [0.5 0.75 1.0 1.5 2.0]

#define DIRECTIONAL_LIGHTMAP    // Lightmap'i yüzey normaline göre yönlendir
#define HELD_LIGHT              // Elde tutulan ışık kaynağının dinamik aydınlatması
#define EMISSIVE_LIGHT          // Işık yayan blokların parlaması
//#define COLORED_GI            // Renkli ortam yansıması (ucuz GI) — pahalı
#define AMBIENT_BRIGHTNESS 1.0  // [0.5 0.75 1.0 1.25 1.5]
// Blok ışığı tonu: 0=Nötr 1=Sıcak(meşale) 2=Soğuk
#define BLOCKLIGHT_TINT 1       // [0 1 2]
#define MIN_LIGHT 0.04          // [0.0 0.02 0.04 0.08 0.12] Gece/mağara taban aydınlığı


/* ===================== GÖLGELER / SHADOWS ================================= */
#define SHADOWS                 // Güneş/ay gölgeleri
#define SHADOW_FILTER           // Yumuşak gölge (PCF)
#define SHADOW_SAMPLES 2        // [1 2 3 4 5] PCF yarıçapı (kalite)
#define SHADOW_SOFTNESS 1.0     // [0.5 1.0 1.5 2.0]
//#define COLORED_SHADOWS       // Renkli (cam/su) gölgeler — daha pahalı
const int shadowMapResolution = 1024;   // [512 1024 1536 2048 3072 4096]
const float shadowDistance = 160.0;     // [80.0 120.0 160.0 240.0 320.0]
const float sunPathRotation = -35.0;    // [-60.0 -50.0 -40.0 -35.0 -30.0 -20.0 -10.0 0.0]
const float shadowDistanceRenderMul = 1.0;
const int noiseTextureResolution = 256;


/* ===================== ATMOSFER / ATMOSPHERE ============================= */
#define VOLUMETRIC_LIGHT        // Volumetrik ışık / tanrı ışınları (god rays)
#define VL_SAMPLES 8            // [4 6 8 12 16 20 24]
#define VL_STRENGTH 1.0         // [0.25 0.5 0.75 1.0 1.5 2.0]

// Sis kalitesi: 0=Kapalı 1=Standart 2=Yüksek
#define FOG_QUALITY 1           // [0 1 2]
#define FOG_DENSITY 1.0         // [0.5 0.75 1.0 1.5 2.0]
#define BORDER_FOG              // Render mesafesi sınırındaki sis

//#define VOLUMETRIC_CLOUDS     // Volumetrik bulutlar (ağır) — kapalıyken 2B bulut
#define CLOUD_COVERAGE 0.5      // [0.3 0.4 0.5 0.6 0.7]
#define CLOUD_HEIGHT 160.0      // [128.0 160.0 192.0 256.0]
#define STARS                   // Gece yıldızları
#define AURORA                  // Kutup ışıkları (gece, açık hava)


/* ===================== SU / WATER ========================================= */
// Su kalitesi: 0=Basit 1=Dalga 2=Dalga+Yansıma 3=Tam(caustics+parallax)
#define WATER_QUALITY 2         // [0 1 2 3]
#define WATER_WAVES             // Dalgalanma
#define WATER_NORMAL_STRENGTH 1.0 // [0.5 1.0 1.5 2.0]
#define WATER_FOG               // Su altı sisi
#define WATER_FOG_DENSITY 1.0   // [0.5 1.0 1.5 2.0]
#define WATER_CAUSTICS          // Su altı ışık desenleri
//#define WATER_PARALLAX        // Su yüzeyi parallax (labPBR gerektirir)
// Yağmur birikintisi: 0=Kapalı 1=Hafif 2=Tam
#define RAIN_PUDDLES 1          // [0 1 2]
#define WETNESS                 // Yağmurda yüzeylerin ıslanması

// --- Yansımalar / Reflections ---
#define SSR                     // Ekran-uzayı yansımalar (su/ıslak/metal)
#define SSR_SAMPLES 16          // [8 16 24 32] Yansıma ışın adımı sayısı
#define SKY_REFLECTION          // Ekranda olmayan yerlerde gökyüzü yansıması


/* ===================== POST-PROCESS ====================================== */
#define BLOOM                   // Parlama (HDR bloom)
#define BLOOM_STRENGTH 0.75     // [0.25 0.5 0.75 1.0 1.5 2.0]
#define TAA                     // Temporal anti-aliasing
//#define DOF                   // Alan derinliği (depth of field)
#define DOF_STRENGTH 1.0        // [0.5 1.0 1.5 2.0]
//#define MOTION_BLUR           // Hareket bulanıklığı
#define MOTION_BLUR_STRENGTH 0.5 // [0.25 0.5 0.75 1.0]
#define SHARPEN                 // Keskinleştirme (TAA yumuşamasını dengeler)
#define SHARPEN_STRENGTH 0.5    // [0.0 0.25 0.5 0.75 1.0]


/* ===================== RENK / COLOR GRADING ============================== */
#define EXPOSURE 1.0            // [0.5 0.75 1.0 1.25 1.5 2.0]
#define CONTRAST 1.0            // [0.8 0.9 1.0 1.1 1.2]
#define SATURATION 1.0          // [0.8 0.9 1.0 1.1 1.2 1.3]
#define VIBRANCE 0.25           // [0.0 0.25 0.5 0.75 1.0] Akıllı doygunluk
#define WHITE_BALANCE 6500      // [5500 6000 6500 7000 7500] Kelvin
#define TINT_R 1.0              // [0.8 0.9 1.0 1.1 1.2]
#define TINT_G 1.0              // [0.8 0.9 1.0 1.1 1.2]
#define TINT_B 1.0              // [0.8 0.9 1.0 1.1 1.2]
// Tonemap: 0=ACES 1=Reinhard 2=Uncharted2 3=AgX
#define TONEMAP 0               // [0 1 2 3]
#define VIGNETTE                // Köşe karartma


/* ===================== TEMA & STİL EFEKTLERİ ============================= */
#define EDGE_OUTLINE_AUTO       // Anime/Apokaliptik temasında kenar çizgisi
//#define EDGE_OUTLINE_FORCE    // Her temada kenar çizgisi
#define EDGE_OUTLINE_THICKNESS 1.0 // [0.5 1.0 1.5 2.0]
#define TOON_SHADING_AUTO       // Anime temasında otomatik cel-shading
//#define TOON_SHADING_FORCE    // Her temada cel-shading
#define TOON_LEVELS 4           // [3 4 5 6] Cel-shading gölge basamağı

#define LENS_FLARE              // Güneş lens parlaması
#define SUN_GLARE               // Güneşe bakınca göz kamaşması (bloom çekirdeği)
#define CHROMATIC_ABERRATION    // Lens renk kayması (ekran kenarlarında)
#define CA_STRENGTH 1.0         // [0.5 1.0 1.5 2.0]
#define FILM_GRAIN              // Film greni
#define FILM_GRAIN_STRENGTH 1.0 // [0.5 1.0 1.5 2.0]

#define RAINBOW                 // Yağmur sonrası gökkuşağı
#define LIGHTNING_FLASH         // Fırtınada şimşek aydınlatması
#define PURKINJE                // Gece mavi kayması (gerçekçi göz tepkisi)
//#define HEAT_HAZE             // Sıcak/çöl temasında ısı dalgalanması
//#define FROST_OVERLAY         // Kış temasında ekran kenarı buzlanması


/* ===================== GELİŞMİŞ / ADVANCED =============================== */
#define labPBR                  // labPBR resource pack desteği (ana anahtar)
#define RESOURCEPACK_NORMALS    // Resource pack normal haritaları
#define RESOURCEPACK_SPECULAR   // Resource pack specular haritaları
#define DITHERING               // Bant (banding) önleyici dither
#define REFRACTION              // Su/cam arkası kırılma


/* ===================== DAHİLİ / INTERNAL (GUI dışı) ====================== */
// Bu değerler menüde görünmez; ince ayar için kod sabitleri.
#define SUN_TEMPERATURE 1.0
#define EXPOSURE_AUTO_MIN 0.35
#define EXPOSURE_AUTO_MAX 2.5

#endif // LIB_SETTINGS_GLSL
