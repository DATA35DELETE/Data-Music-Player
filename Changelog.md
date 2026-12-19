# Data Music Player 1.3.5v : Shared Library Resolution & Stability Update

### 🐛 Düzeltilenler & İyileştirilenler
- **Kütüphane Bulamama Sorunları:** Uygulamanın çalışma zamanında ihtiyaç duyduğu dinamik/paylaşımlı kütüphaneleri bulamamasından kaynaklanan açılış ve yükleme hataları giderildi.

---

# Data Music Player 1.3.4v : Bugfix & Stability Update

### 🐛 Düzeltilenler & İyileştirilenler
- **Genel Hata Düzeltmeleri:** Uygulama genelindeki kararlılığı ve çalışma akışını etkileyen çeşitli hatalar giderildi.

---

# Data Music Player 1.3.3v : UI Polish & Stability Update

### 🐛 Düzeltilenler & İyileştirilenler
- **Arayüz İyileştirmeleri ve Görsel Düzeltmeler:** Uygulama genelindeki görsel uyumsuzluklar ve arayüz bileşenlerinde yaşanan çeşitli yerleşim/görünüm sıkıntıları giderildi.
- **Genel Hata Düzeltmeleri:** Kararlılığı ve kullanıcı deneyimini etkileyen çeşitli hatalar çözüldü.

---

# Data Music Player 1.3.2v : Albums, MKA Support & NetAPI Fixes

### ✨ Eklenenler
- **Albüm Özelliği:** Müzik kütüphanesinde parçaların albümlere göre gruplanıp görüntülenebilmesini sağlayan albüm görünümü ve desteği eklendi.
- **MKA Dosya Formatı Desteği:** Ses formatları arasına Matroska Audio (`.mka`) dosyalarının oynatılması ve kütüphane taramasına dahil edilmesi eklendi.
- **Pencere Başlığında Sürüm Bilgisi:** Uygulama penceresinin üst başlık çubuğuna aktif sürüm numarasını gösteren sürüm bilgisi eklendi.

### 🐛 Düzeltilenler & İyileştirilenler
- **Sanatçı İsimlerini Algılama İyileştirmesi:** Ses dosyalarının meta verilerinden (etiketlerden) ve dosya bilgilerinden sanatçı isimlerini ayrıştırma/bulma işlemleri güçlendirildi.
- **NetAPI Müzik Atlama Düzeltmesi:** Soket tabanlı **NetAPI** arayüzündeki sonraki/önceki parçaya atlama fonksiyonlarında yaşanan hatalar giderildi.
- **Paketlerdeki TagLib Kütüphane Sorunu:** Kurulum paketlerinde (`.deb`, `.rpm`, `.pkg.tar.zst` vb.) yaşanan **TagLib** bağımlılık ve kütüphane bağlantı sorunları çözüldü.
- **Genel Hata Düzeltmeleri:** Uygulama genelindeki çeşitli hatalar ve kararlılık sorunları giderildi.

---

# Data Music Player 1.3.1v : Native Packages & NetAPI Update

### ✨ Eklenenler
- **Platforma Özel Kurulum Paketleri:** Farklı işletim sistemleri ve dağıtımlar için yerel kurulum paketleri eklendi:
  - **Linux:** Debian/Ubuntu (`.deb`), Fedora/RHEL (`.rpm`), Arch Linux (`.pkg.tar.zst`) paketleri ve taşınabilir **AppImage** desteği sayesinde kullanıcıların kendi yerel paket yöneticileri üzerinden kolay kurulum yapabilmesi sağlandı.
  - **Windows:** Doğrudan sistem kurulumu için Windows Installer (`.msi`) paketi eklendi.
- **NetAPI (Yerel Socket İletişim Arayüzü):**
  - Diğer **Data** uygulamalarının (örneğin *Data Text Editor*) soket sistemi üzerinden **Data Music Player** ile haberleşmesini sağlayan **NetAPI** altyapısı eklendi.
  - İleriye dönük entegrasyonlara temel oluşturan bu arayüz etkinleştirildiğinde harici uygulamalar üzerinden çalan müziği görüntüleme ve parça değiştirme gibi kontroller desteklenir.

---

# Data Music Player 1.3v : Lossless, WebM & ZIP Playlist Update

### ✨ Eklenenler
- **Yeni Ses Formatları (FLAC, WAV ve WebM):** Mevcut formatlara ek olarak kayıpsız **FLAC**, **WAV** ve **WebM** ses dosyalarının oynatılması ve kütüphane taramasına dahil edilmesi sağlandı.
- **ZIP ile Oynatma Listesi Taşıma ve Sıkıştırma:** Oynatma listelerinin ve ilgili içeriklerin **ZIP** arşivleri halinde paketlenip sıkıştırılması ve başka cihazlarda kolayca açılıp aktarılabilmesi eklendi.
- **İndirme Klasörü Seçimi:** İndirilen müziklerin kaydedileceği hedef klasörü kullanıcıların seçebilmesi için klasör belirleme desteği eklendi.

### 🐛 Düzeltilenler & İyileştirilenler
- **Genel Hata Düzeltmeleri:** Kararlılık ve oynatma/kütüphane akışını etkileyen çeşitli hatalar giderildi.

---

# Data Music Player 1.2.2v : UI Polish, Responsive Layout & Qt 6.4 Compatibility Update

### ✨ Eklenenler
- **Genişliğe Göre Duyarlı Görünüm (Responsive Layout):** Pencere genişliği daraltıldığında arayüzdeki menü ve ana içerik bölümlerinin otomatik olarak gizlenip görünmez hale getirilmesini sağlayan uyarlanabilir yerleşim özelliği eklendi.
- **İndirme Modu Seçeneği (Tekli / Oynatma Listesi):** Medya indiriciye indirme sırasında tek parça veya tüm oynatma listesi arasında seçim yapma seçeneği eklendi; böylece yanlışlıkla tüm listenin indirilmesinin önüne geçildi.
- **Müzik Yolları Sıfırlama Butonu:** Kütüphane ayarlarına tanımlı müzik dizinlerini tek tıkla varsayılan haline döndürebilen sıfırlama butonu eklendi.
- **Boş Liste ve Hata Uyarıları:** Kütüphanede veya listelerde medya bulunmadığında oluşabilecek çökmeleri önlemek amacıyla ilgili ekranlara bilgilendirici *"Müzik bulunamadı"* uyarıları eklendi.

### 🐛 Düzeltilenler & İyileştirilenler
- **Qt 6.4.2 Uyumluluğu:** Linux dağıtımlarındaki derleme (build) sorunlarını gidermek amacıyla kod tabanı **Qt 6.4.2** sürümüyle tam uyumlu hale getirildi.
- **Oynatma Listesi Ekleme ve Görünüm Düzeltmeleri:**
  - Oynatma listelerine müzik eklenirken yaşanan sorun giderildi.
  - Oynatma listesi oluşturucu sayfasında müzik isimlerinin görünmemesine neden olan arayüz hatası düzeltildi.
- **Turuncu Tema Geçiş Düzeltmesi:** Turuncu tema seçiliyken arayüz bileşenleri arasındaki renk ve stil geçişlerinde yaşanan görsel tutarsızlıklar giderildi.
- **Pencere İkonları:** Uygulama pencereleri ve alt diyaloglarda eksik veya hatalı görünen pencere ikonları düzeltildi.
- **Arayüz Terminolojisi Güncellemesi:** Uygulama genelindeki metinlerde tutarlılık sağlamak adına *"Şarkı"* ifadeleri *"Müzik"* olarak güncellendi.

---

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
