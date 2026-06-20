#version 330 compatibility
// Son aşama: pozlama + tonemap + TEMA derecelendirme + lens/film efektleri + çıkış.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/util/spaceConversion.glsl"
#include "/lib/util/noise.glsl"
#include "/lib/color/tonemap.glsl"
#include "/lib/color/colorConvert.glsl"
#include "/lib/color/themes.glsl"
#include "/lib/post/dof.glsl"
#include "/lib/post/effects.glsl"

in vec2 texcoord;

void main(){
    ThemeParams th = getTheme(THEME);
    float strength = THEME_STRENGTH;

    // ısı dalgalanması (örnekleme öncesi)
    vec2 uv = texcoord + heatHazeOffset(texcoord);

    // taban örnek (kromatik sapma)
    vec3 color;
#ifdef CHROMATIC_ABERRATION
    color = chromaticAberration(colortex0, uv, CA_STRENGTH * (0.5 + th.chromatic));
#else
    color = texture(colortex0, uv).rgb;
#endif

    // keskinleştirme
#ifdef SHARPEN
    color += sharpenHighpass(colortex0, uv) * SHARPEN_STRENGTH;
#endif

    float depth = texture(depthtex0, uv).r;

    // alan derinliği
    color = applyDOF(color, uv, depth);

    // gece mavi kayması
    color = applyPurkinje(color);

    // lens flare (HDR)
    color = applyLensFlare(color, uv);

    // bloom
#ifdef BLOOM
    color += texture(colortex5, uv).rgb * BLOOM_STRENGTH * th.bloomMul;
#endif

    // pozlama (kullanıcı * tema * otomatik göz uyumu)
    float autoExp = mix(1.4, 0.9, float(eyeBrightnessSmooth.y) / 240.0);
    autoExp = clamp(autoExp, EXPOSURE_AUTO_MIN, EXPOSURE_AUTO_MAX);
    color *= EXPOSURE * mix(1.0, th.exposure, strength) * autoExp;

    // tonemap -> LDR
    color = applyTonemap(color);

    // TEMA renk derecelendirme
    color = applyThemeGrade(color, th, strength);

    // kullanıcı renk ayarları
    color = whiteBalance(color, float(WHITE_BALANCE));
    color = applySaturation(color, SATURATION);
    color = applyVibrance(color, VIBRANCE);
    color = applyContrast(color, CONTRAST);
    color *= vec3(TINT_R, TINT_G, TINT_B);

    // vinyet
#ifdef VIGNETTE
    color = applyVignette(color, uv, th.vignette);
#endif

    // film greni
#ifdef FILM_GRAIN
    color = applyFilmGrain(color, uv, FILM_GRAIN_STRENGTH * (0.4 + th.grain));
#endif

    // ekran buzlanması
    color = applyFrost(color, uv);

    // çıkış: gama + dither
    color = max(color, 0.0);
    vec3 srgb = linearToSrgb(color);
#ifdef DITHERING
    srgb += (hash12(uv * vec2(viewWidth, viewHeight) + float(frameCounter & 255)) - 0.5) / 255.0;
#endif
    gl_FragColor = vec4(srgb, 1.0);
}
