# 🌈 Prizma Shaders — Geliştirme Planı (Roadmap)

> Iris + OptiFine uyumlu, Minecraft Java Edition için sıfırdan, tam donanımlı, **patatesten canavara** ölçeklenen shader paketi.

---

## 0. Hedefler

- **Tek kod tabanı**, 5 hazır performans profili (🥔 Patates → ⚡ Ultra).
- **Oyun içi ayar menüsü** (OptiFine/Iris `shaders.properties` GUI'si).
- **3 görsel stil** (Dengeli / Canlı / Sinematik) menüden seçilebilir.
- `#version 330 compatibility` → 2010 sonrası neredeyse tüm GPU'larda çalışır.
- Iris 1.6+ ve OptiFine HD U I+ ile uyumlu.

> **Sürüm notu:** "26. sürüm" = en güncel Minecraft sürümleri. Iris/OptiFine shader formatı
> sürümden bağımsız olduğundan 1.21 / 1.26 fark etmez; aynı paket çalışır.

---

## 1. Mimari (Render Pipeline)

```
shadow            → gölge haritası (depth + renkli gölge)
  │
gbuffers (opak)   → terrain/entity/block/hand: albedo+normal+lightmap+material yaz
  │
deferred          → G-buffer'ı oku → PBR aydınlatma (güneş/ay + gölge + ambient + blocklight + SSAO)
deferred1           ve gökyüzü (atmosferik saçılım) hesapla → colortex0'a yaz
  │
gbuffers (saydam) → su/cam/parçacık/bulut/hava: ileri (forward) çizim, kırılma + yansıma
  │
composite         → volumetrik ışık + sis (god rays)
composite1        → SSR (ekran-uzayı yansımalar)
composite2        → renkli GI + cel-shading + kenar çizgisi (tema bazlı stilize)
composite3/4      → bloom (downsample / upsample) + lens flare
composite5        → TAA (temporal AA) + DOF (alan derinliği)
  │
final             → pozlama + tonemap + TEMA renk derecelendirme + kromatik sapma
                    + film greni + vinyet + keskinleştirme
```

### Buffer düzeni (colortex)
| Buffer | Format | İçerik |
|---|---|---|
| colortex0 | RGBA16F | Ana sahne rengi (HDR) |
| colortex1 | RGBA16 | Sıkıştırılmış normal (xy) + lightmap (z=blok, w=gök) |
| colortex2 | RGBA8 | materialID + labPBR (pürüzsüzlük / metaliklik / emisyon) |
| colortex3 | RGBA16F | Bloom / geçici ara buffer |
| colortex4 | RGBA16F | TAA geçmiş (history) — `clear=false` |
| colortex5 | RGBA16F | Volumetrik / aux birikim — `clear=false` |

---

## 2. Dosya yapısı

```
shaders/
  shaders.properties          # buffer formatları, profiller, GUI düzeni, render bayrakları
  lang/ { tr_TR.lang, en_US.lang }
  lib/
    settings.glsl             # TÜM #define ayarları (GUI buradan beslenir)
    common.glsl               # ortak sabitler + sık kullanılan uniformlar
    util/ { encoding, spaceConversion, noise, dither }
    color/ { tonemap, colorConvert }
    atmosphere/ { sky, clouds, fog, stars }
    lighting/ { shadows, ao, brdf, light }
    water/ { waves, waterFog }
    post/ { bloom, dof, taa }
  programs/                   # paylaşılan gövdeler (thin wrapper'lar buradan include eder)
    gbuffers_solid.{vsh,fsh}
    gbuffers_translucent.{vsh,fsh}
    gbuffers_sky.{vsh,fsh}
    ...
  shadow.{vsh,fsh}
  gbuffers_*.{vsh,fsh}        # ince sarmalayıcılar (#define + #include)
  deferred*.{vsh,fsh}
  composite*.{vsh,fsh}
  final.{vsh,fsh}
```

Çoğu `gbuffers_*` dosyası, kod tekrarını önlemek için `programs/` altındaki ortak gövdeyi
`#include` eden 4-5 satırlık sarmalayıcıdır → tutarlılık + bakım kolaylığı.

---

## 3. Profiller (performans presetleri)

| # | Profil | Gölge | VL | SSAO | SSR | Bloom | TAA | DOF | Bulut |
|---|--------|-------|----|----|-----|-------|-----|-----|-------|
| 1 | 🥔 Patates | ✗ | ✗ | ✗ | ✗ | ✗ | ✗ | ✗ | 2D |
| 2 | Düşük | 1024 sert | ✗ | ✗ | ✗ | ✓ | ✗ | ✗ | 2D |
| 3 | Orta ★ | 1024 yumuşak | düşük | ✓ | ✓ | ✓ | ✓ | ✗ | 2D |
| 4 | Yüksek | 2048 yumuşak | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 2D |
| 5 | ⚡ Ultra | 4096 renkli | yüksek | ✓ | tam | ✓ | ✓ | ✓ | volumetrik |

★ = varsayılan.

---

## 4. Temalar (`THEME`) — oyunun ruhunu değiştirir

Her tema; renk derecelendirme + atmosfer tonu + bloom + stil efektlerinin hazır bir paketidir.
`THEME_STRENGTH` ile etkisi yumuşatılabilir; üstüne manuel renk kaydırıcıları uygulanır.

| # | Tema | His | Öne çıkan efektler |
|---|------|-----|--------------------|
| 0 | Dengeli | doğal/gerçekçi | ACES, nötr |
| 1 | Canlı | parlak/oyunsu | +doygunluk, +bloom |
| 2 | Sinematik | film | teal-orange, film greni, hafif kromatik |
| 3 | Fantastik | büyülü | mor-altın tint, eterik bloom, gökkuşağı |
| 4 | Korku | tedirgin | desatürasyon, soğuk sis, ağır vinyet, film greni |
| 5 | Altın Saat | sıcak | turuncu güneş, yumuşak ışık, lens flare |
| 6 | Kış/Soğuk | buzlu | mavi tint, frost overlay, soğuk gölge |
| 7 | Vaporwave | neon retro | magenta-cyan, güçlü kromatik + bloom |
| 8 | Anime/Toon | çizgi film | cel-shading + kenar çizgisi, yüksek doygunluk |
| 9 | Apokaliptik | distopik | sepya, toz, kenar çizgisi, sönük renk |
| 10 | Rüya/Pastel | yumuşak | pastel renk, hafif bloom, düşük kontrast |
| 11 | Gece Doğası | huzurlu gece | aurora, yıldız vurgusu, mavi saat |

## 4b. Ek özellikler (yeni)

- **Cel-shading + kenar çizgisi** (sobel kenar): Anime/Apokaliptik temalarda otomatik, her temada zorlanabilir.
- **Renkli GI** (ucuz ekran-uzayı renk sıçraması) — Yüksek/Ultra profillerde.
- **Lens flare & güneş kamaşması**, **kromatik sapma**, **film greni** — tema bazlı yoğunluk.
- **Gökkuşağı** (yağmur sonrası), **şimşek aydınlatması** (fırtına).
- **Purkinje** (gece mavi kayması), **ısı dalgalanması** (çöl), **frost overlay** (kış).

---

## 5. Uygulama aşamaları

- [x] **Faz 0** — Scaffolding: README, LICENSE, .gitignore, PLAN
- [x] **Faz 1** — `shaders.properties` + `settings.glsl` (yapılandırma çekirdeği)
- [x] **Faz 2** — Ortak kütüphaneler (encoding, space, noise, color, brdf)
- [x] **Faz 3** — Atmosfer (gökyüzü saçılımı, sis, yıldız, bulut)
- [x] **Faz 4** — Gölge geçişi (`shadow`) + gölge kütüphanesi (PCF, renkli)
- [x] **Faz 5** — G-buffer programları (terrain/entity/hand/textured/...)
- [x] **Faz 6** — `deferred` (PBR aydınlatma + gökyüzü birleştirme + SSAO)
- [x] **Faz 7** — Su/saydam (`gbuffers_water`): dalga, kırılma, caustics
- [x] **Faz 8** — `composite` zinciri: volumetrik ışık, SSR, bloom, TAA, DOF
- [x] **Faz 9** — `final`: pozlama, tonemap, renk derecelendirme, vinyet, keskinleştirme
- [x] **Faz 10** — Dil dosyaları (TR/EN) + kurulum dokümanı (`docs/INSTALL.md`)
- [x] **Faz 11** — Doğrulama: derleme/uniform tutarlılık geçişi, kurulum testi notları

---

## 6. Doğrulama / Test

Bu ortamda Minecraft çalıştırılamadığından test stratejisi:
1. Tüm `gbuffers/composite` çiftlerinde **varying tutarlılığı** (vsh ↔ fsh) kontrolü.
2. Kullanılan **uniform/attribute**'ların OptiFine/Iris tarafından sağlandığının doğrulanması.
3. `shaders.properties`'teki her opsiyonun `settings.glsl`'de tanımlı olması (çapraz kontrol).
4. Kurulum + sürüm uyumluluğu için `docs/INSTALL.md` adımları.

> Gerçek görsel test, kullanıcı tarafında Iris/OptiFine ile yapılır (kurulum rehberi verilir).
