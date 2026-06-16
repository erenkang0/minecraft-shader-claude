# 🌈 Prizma Shaders

> Minecraft **Java Edition** için sıfırdan yazılmış, **Iris + OptiFine** uyumlu, tam donanımlı bir shader paketi.
> **🥔 Patates PC'den ⚡ canavar PC'ye** kadar ölçeklenir; her şey oyun içi menüden ayarlanabilir.

<p align="center"><i>Realistic ışıklandırma • yumuşak gölgeler • volumetrik ışık • su yansımaları • bloom • 3 görsel stil</i></p>

---

## ✨ Özellikler

- ☀️ **Gölgeler** — PCF yumuşak gölge, renkli (cam/su) gölgeler, ayarlanabilir çözünürlük (512–4096).
- 🌫️ **Volumetrik ışık** ("god rays") + mesafe sisi + sınır sisi.
- 🌍 **Atmosferik gökyüzü** — fiziksel saçılıma dayalı gündoğumu/günbatımı, yıldızlar, aurora.
- 💧 **Gelişmiş su** — dalgalar, kırılma (refraction), caustics, su altı sisi.
- 🌧️ **Islaklık & birikinti** — yağmurda yansıyan zemin.
- 🔆 **PBR aydınlatma** — labPBR resource pack desteği (normal + specular haritaları).
- 🪞 **SSR** — ekran-uzayı yansımalar (su, ıslak ve metalik yüzeyler).
- 🌑 **SSAO** — ekran-uzayı ortam örtüsü (temas gölgeleri).
- 🎬 **Post-process** — Bloom, TAA, alan derinliği (DOF), motion blur, keskinleştirme.
- 🎭 **12 tema** — oyunun ruhunu değiştir: Dengeli, Canlı, Sinematik, Fantastik, Korku, Altın Saat, Kış, Vaporwave, Anime/Toon, Apokaliptik, Rüya/Pastel, Gece Doğası.
- 🖌️ **Stil efektleri** — cel-shading + kenar çizgisi, lens flare, kromatik sapma, film greni, gökkuşağı, şimşek, gece mavi kayması (Purkinje), renkli GI.
- 🎨 **Tam renk derecelendirme** — pozlama, kontrast, doygunluk, vibrance, beyaz dengesi (Kelvin), RGB tint, 4 tonemap (ACES/Reinhard/Uncharted2/AgX).
- ⚙️ **5 performans profili** + ince ayar menüsü (TR & EN).

---

## 🚀 Kurulum

### Iris (önerilen)
1. [Iris Installer](https://irisshaders.dev/) veya Fabric + Iris kur.
2. Bu paketi `.zip` yap **ya da** klasörü doğrudan kullan.
3. Minecraft → **Video Settings → Shader Packs** → klasörü aç → `prizma` koy → seç.

### OptiFine
1. [OptiFine](https://optifine.net/) kur.
2. Minecraft → **Options → Video Settings → Shaders** → **Shaders Folder** → paketi koy → seç.

> Paketi klasör olarak kullanacaksan: içinde `shaders/` klasörü olan **bu klasörü** shaderpacks içine kopyala.
> `.zip` yapacaksan: kök dizinde `shaders/` görünecek şekilde sıkıştır (bu repo öyle yapılandırıldı).

Detaylı adımlar: **[docs/INSTALL.md](docs/INSTALL.md)**

---

## ⚙️ Profiller

| Profil | Kimin için | Öne çıkanlar |
|---|---|---|
| 🥔 **Patates** | çok zayıf / entegre GPU | gölge yok, sadece güzel renk + ışık + basit su |
| **Düşük** | zayıf PC | sert gölge + bloom |
| **Orta** ★ | orta PC | yumuşak gölge, SSAO, SSR, volumetrik (düşük), TAA |
| **Yüksek** | iyi PC | 2048 gölge, tam volumetrik, DOF |
| ⚡ **Ultra** | güçlü PC | 4096 renkli gölge, volumetrik bulut, motion blur |

Profili **Video Settings → Shaders → Shader Options → Profile** üzerinden değiştir.

---

## 🎭 Temalar

`Shader Options → Tema → Tema`. Her tema renk + atmosfer + efekt paketidir; `Tema Gücü` ile yumuşatılır.

| Tema | His | Tema | His |
|---|---|---|---|
| **Dengeli** | doğal/gerçekçi | **Kış/Soğuk** | mavi, buzlu |
| **Canlı** | parlak, oyunsu | **Vaporwave** | neon magenta-cyan |
| **Sinematik** | film, teal-orange | **Anime/Toon** | cel-shading + çizgi |
| **Fantastik** | büyülü mor-altın | **Apokaliptik** | sepya, distopik |
| **Korku** | tedirgin, soğuk | **Rüya/Pastel** | yumuşak pastel |
| **Altın Saat** | sıcak gün batımı | **Gece Doğası** | aurora + yıldız |

---

## 🗂️ Proje yapısı

```
shaders/            # shader paketinin kendisi (Iris/OptiFine bunu okur)
docs/               # PLAN, kurulum, ayar rehberi
README.md
LICENSE             # MIT
```

Mimari ve yol haritası için **[docs/PLAN.md](docs/PLAN.md)**.

---

## 🤝 Katkı & Lisans

MIT lisansı. Issue/PR açabilirsin. Performans/uyumluluk geri bildirimleri çok değerli.

---

<sub>Prizma Shaders — Java Edition (Iris/OptiFine). "26. sürüm" dahil güncel Minecraft sürümleriyle uyumlu.</sub>
