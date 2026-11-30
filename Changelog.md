# Data Music Player 1.2.1v : Favorites & Build Optimization Update

### ✨ Eklenenler
- **Favori Butonu Desteği:** Oynatıcı arayüzüne parçaları hızlıca favorilere ekleyip çıkarabilmeyi sağlayan favori butonu eklendi.
- **Varsayılan İndirilenler Dizini:** İlk açılışta sistemin **İndirilenler (`Downloads`)** klasörü otomatik olarak varsayılan müzik kütüphanesi dizinlerine eklendi.

### 🐛 Düzeltilenler & İyileştirilenler
- **Linux Derleme (Build) Düzeltmeleri:** Linux ortamlarında derleme sürecinde karşılaşılan bağımlılık ve yapılandırma sorunları giderildi.
- **CMakeLists Optimizasyonu:** `CMakeLists.txt` dosyası farklı işletim sistemlerine (Linux, Windows vb.) özel derleme kuralları ve kütüphane yollarıyla daha kararlı çalışacak şekilde optimize edildi.
- **Release Derleme Yapılandırması:** Dağıtım paketleri ve derleme çıktıları doğrudan optimize edilmiş **Release** sürüm profillerine göre yapılandırıldı.

---

# Data Music Player 1.2v : Opus and AAC Update

### ✨ Eklenenler
- **Medya Silme Desteği (`musicremove`):** Kütüphane dizinlerindeki ses dosyalarını listeleyip arayabilen, çoklu seçimle seçilen parçaları kütüphaneden/diskten kaldırabilen yeni medya silme penceresi eklendi.
- **Opus ve AAC (`.m4a`) Desteği:**
  - `.mp3` formatına ek olarak `.opus` ve `.m4a` (AAC) ses dosyalarının oynatılması ve kütüphane taramasına dahil edilmesi sağlandı.
  - **TagLib Entegrasyonu:** Opus (`XiphComment` / `FLAC::Picture`) ve M4A (`MP4::Tag` / `covr`) dosyalarından gömülü albüm kapaklarının ayrıştırılması ve önbelleğe alınması eklendi.
  - **Medya İndirici Format Seçeneği:** `yt-dlp` üzerinden indirme yaparken `opus`, `m4a` (AAC) ve `mp3` format seçimi desteği eklendi.
- **Bileşen ToolTip'leri:** Arayüzdeki butonlar, kontroller ve liste bileşenleri için açıklayıcı ipucu metinleri (`ToolTip`) eklendi.

### 🐛 Düzeltilenler & İyileştirilenler
- **Linux Multimedya Tuşları:** Linux masaüstü ortamlarında multimedya tuşlarıyla yaşanan sorunlar giderildi; **MPRIS2** (`org.mpris.MediaPlayer2` / `MprisPlayer`) D-Bus arayüzü ve **QHotkey** medya kısayollarıyla (`Play/Pause`, `Next`, `Previous`) kararlı kontrol sağlandı.

---
