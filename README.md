# ZekaKöprü 3D

**ZekaKöprü 3D**, Godot 4.8 ile geliştirilmiş **LogicLike tarzı** 3D eğitici beyin ve mantık egzersizi oyunudur (Android odaklı, dikey ekran). **Okul Öncesi'nden 12. Sınıfa** kadar **4 akademi**, **40 dünya**, **200 bölüm** ve **600 yıldız** içerir.

## İndir (Android APK)

- Son sürüm imzalı APK (`arm64-v8a` + `x86_64`): **[GitHub Releases — ZekaKöprü 3D v2.0.0](https://github.com/unaldemirkiran/zeka-kopru-3d/releases/latest)**

## Ekran Görüntüleri

| Ana Ekran (4 Akademi) | 3×3 Mantık Matrisi | YKS Denklem Sistemi |
| :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" width="240" alt="ZekaKöprü 3D Ana Ekran" /> | <img src="docs/screenshots/logic_matrix.png" width="240" alt="3x3 Mantık Matrisi" /> | <img src="docs/screenshots/logic_yks.png" width="240" alt="YKS Denklem Sistemi" /> |

| Matematik 4 İşlem | Türkçe Kelime (9 Harf) | Okul Öncesi Eşleştirme |
| :---: | :---: | :---: |
| <img src="docs/screenshots/math_bridge.png" width="240" alt="Matematik 4 İşlem Köprüsü" /> | <img src="docs/screenshots/word_bridge.png" width="240" alt="Türkçe Kelime Köprüsü" /> | <img src="docs/screenshots/preschool_match.png" width="240" alt="Okul Öncesi Renk Eşleştirme" /> |

## Akademiler ve İçerik

1. **🧠 Mantık & Zeka (1–12. Sınıf • 12 Dünya • 60 Bölüm)**
   - Sayı dizileri (`+n`, `×2`, Fibonacci, kareler/küpler, iki adımlı kurallar)
   - Emoji teraziler & denklem sistemleri
   - `2×2` ve `3×3` görsel/sayısal matrisler
   - Şifre/kriptoloji ve özel operatörler (`★`)
   - Türkçe analoji ve çıkarım bilmeceleri (İlkokul, LGS ve YKS düzeyinde)
   - Açıklamalı çözüm (**AHA!**), **Günlük Zeka** ve **Sonsuz Zeka**

2. **🔢 Matematik 4 İşlem (1–12. Sınıf • 12 Dünya • 60 Bölüm)**
   - Toplama, çıkarma, çarpma, bölme, parantez & işlem önceliği, negatif sayılar, üs, karekök, faktöriyel, mutlak değer ve denklem
   - Garanti tam sayı sonuçlar
   - **Sayı Klavyesi** ve **4 Şıklı Mod** (oyun içinden anında geçiş)

3. **📝 Türkçe Kelime (1–12. Sınıf • 12 Dünya • 60 Bölüm)**
   - **44.533** okul güvenli TDK kelimesi (`2–9` harf) ve **255** emoji ipucu
   - Türkçe `i/İ`, `ı/I` ve şapkalı harf (`â/î/û`) desteği
   - Altın kilitli başlangıç harfleri, `2×` bonus köprüler, kombo çarpanı ve **Kelime Defterim**

4. **🧸 Okul Öncesi (4–6 Yaş • 4 Dünya • 20 Bölüm)**
   - Renk, şekil ve nesne eşleştirme
   - Hayvan–yemek, hayvan–yuva, günlük ilişki ve **Farklıyı Bul**
   - Az–çok, büyük–küçük, hızlı–yavaş, sıcak–soğuk, uzun–kısa karşılaştırma
   - Renkli örüntü tamamlama ve `1–9` görsel sayma

## Öne Çıkan Özellikler

- **Zeka Rütbesi (XP)** ve tüm 4 akademiyi takip eden **Profil & Kelime Defterim**
- **8 eklemli 3D karakter** (Tilki Pati, Panda Pofuduk, Tavşan Zıpzıp, Baykuş Bilge, Penguen Buzul, Kedi Pamuk, Robot Zeka, Ejderha Alev)
- **Godot 4 Mobile (Vulkan)** 3D diorama sahneleri, parçacık/konfeti efektleri ve sentezlenmiş marimba ses efektleri
- **Günlük Görevler** (`+50 🪙` ödül), kombo çarpanı (`🔥 x2–x5`) ve **Sonsuz Mod**

## Proje Yapısı

```text
├── project.godot          # Godot 4.8 proje ayarları ve autoload tanımları
├── export_presets.cfg     # Android dışa aktarma ayarları (com.zekakopru.oyun3d)
├── assets/
│   ├── data/turkish_words.json  # 44.533 kelimelik Türkçe sözlük ve 255 ipucu
│   └── fonts/                   # Bold / ExtraBold yazı tipleri
├── scenes/
│   ├── Main.tscn
│   └── BridgeWorld3D.tscn
└── scripts/
    ├── MainUI.gd          # LogicLike tarzı arayüz ve oyun döngüsü
    ├── BridgeWorld3D.gd   # 3D ada, köprü, karakter ve efekt sahnesi
    ├── LogicData.gd       # Mantık & Zeka bulmaca üreticisi (60 bölüm)
    ├── MathGenerator.gd   # 4 İşlem matematik üreticisi (60 bölüm)
    ├── PreschoolData.gd   # Okul öncesi etkinlikleri (20 bölüm)
    ├── WordDB.gd          # Türkçe kelime doğrulama ve ipucu sistemi
    ├── LevelData.gd       # 1–12. sınıf dünya temaları ve 8 karakter
    ├── SaveManager.gd     # Yerel kayıt (yıldız, puan, altın, XP, defter)
    └── SoundFX.gd         # Marimba ses efektleri ve Türkçe TTS
```

## Çalıştırma ve Android APK Derleme

### Gereksinimler
- **Godot 4.8** (Mobile / Vulkan renderer)
- **Android SDK** (`platforms;android-36`, `build-tools;36.0.0`+) ve JDK (Android export için)
- Godot 4.8 Android Export Templates

### Çalıştırma
1. Godot 4.8 Project Manager ile bu klasördeki `project.godot` dosyasını açın.
2. **Play (F5)** ile masaüstünde test edebilirsiniz.

### Android APK Export (CLI)
```powershell
godot --headless --path . --export-debug "Android" "build/ZekaKopru3D.apk"
```

> Not: `.godot/` önbellek klasörü ve derlenen `.apk` dosyaları `.gitignore` ile depo dışında tutulur. Hazır APK dosyaları GitHub Releases üzerinden paylaşılabilir.
