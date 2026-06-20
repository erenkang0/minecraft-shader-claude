# 🌈 Prizma Shaders — Kurulum Rehberi

## Gereksinimler
- **Minecraft Java Edition** (güncel sürümler; "1.26" dahil format uyumludur).
- **Iris** (önerilen) **veya** **OptiFine**.
- OpenGL 3.3+ destekleyen bir GPU (2010 sonrası neredeyse tüm kartlar).

---

## A) Iris ile (önerilen)

1. **Fabric Loader** + **Iris** kur (ya da hazır [Iris Installer](https://irisshaders.dev/)).
2. Oyunu başlat → **Video Settings → Shader Packs**.
3. **"Open Shader Pack Folder"** ile `shaderpacks` klasörünü aç.
4. Bu projeyi oraya koy:
   - **Klasör olarak:** içinde `shaders/` klasörü bulunan **bu depo klasörünü** kopyala
     (örn. `shaderpacks/Prizma/shaders/...`).
   - **veya .zip olarak:** kök dizinde `shaders/` görünecek şekilde sıkıştır.
5. Listeden **Prizma**'yı seç → **Apply / Done**.

## B) OptiFine ile

1. [OptiFine](https://optifine.net/) (sürümüne uygun) kur.
2. Oyun → **Options → Video Settings → Shaders**.
3. **"Shaders Folder"** → paketi koy (A'daki gibi klasör ya da .zip).
4. Listeden **Prizma**'yı seç.

---

## İlk ayar önerisi

1. **Shader Options → Profile** ile PC'ne uygun profili seç:
   - Takılıyorsa **🥔 Patates** veya **Düşük**.
   - Akıcıysa **Orta** (varsayılan), **Yüksek** ya da **⚡ Ultra**.
2. **Tema ve Stil** menüsünden bir tema dene (Dengeli, Sinematik, Anime…).
3. İstersen **Renk Ayarı**'ndan pozlama/doygunluk gibi ince ayarları yap.

> Menü Türkçe görünmüyorsa: Minecraft dilini **Türkçe** yap ya da
> `Options → Language → Türkçe`. (İngilizce dil dosyası da pakete dahildir.)

---

## PBR doku paketi (opsiyonel)

Daha gerçekçi yüzeyler için **labPBR** uyumlu bir resource pack ekleyebilirsin
(normal + specular haritaları). Prizma bunları otomatik kullanır
(**Gelişmiş → labPBR** açık olmalı).

---

## Sık karşılaşılan sorunlar

- **Siyah ekran / çökme:** Iris/OptiFine sürümünü güncelle; profili **Patates**'e al.
- **Çok karanlık/parlak:** **Renk Ayarı → Pozlama**'yı değiştir.
- **FPS düşük:** Profili düşür; **Gölge Çözünürlüğü**, **SSR**, **Volumetrik Işık** ve
  **Bulutlar**'ı kapat.
- **Su/yansıma garip:** **Su Kalitesi**'ni 2'ye al, **SSR**'yi kapatıp dene.
