# GO Bağlan · Claude için uygulama promptu

GO Bağlan’ın web indirme sayfasını ve Windows, macOS ve Android uygulama yüzeylerini aşağıdaki beş ChatGPT Image tasarımını esas alarak uygula. Uygulamayı uzaktan destek alan bir veli ya da personel ve bağlantıyı başlatan destek görevlisi kullanacak. İlk grup kendi kimliğini, ikinci grup karşı cihazın kimliğinin girileceği alanı ilk bakışta bulabilmeli.

## Birincil görsel kaynaklar

| Yüzey | Tam ekran kompozisyonu | Uygulama ilkesi |
| --- | --- | --- |
| Masaüstü web | [Masaüstü indirme sayfası](tasarim/web-masaustu.png) | Üç platform yan yana. Her birinin indirme seçenekleri aynı önem ve boyutta. |
| Mobil web | [Mobil indirme sayfası](tasarim/web-mobil.png) | Üç platform alt alta. Her bağlantı dokunmaya elverişli. |
| Windows | [Windows uygulaması](tasarim/windows-uygulama.png) | Windows pencere kontrolleri, cihaz bilgileri, bağlantı alanı ve oturum geçmişi. |
| macOS | [macOS uygulaması](tasarim/macos-uygulama.png) | macOS pencere kontrolleri, “Bu Mac” ve yerel klavye davranışları. |
| Android | [Android uygulaması](tasarim/android-uygulama.png) | Dikey yerleşim, dokunma alanları, geri hareketi ve ekran klavyesine uygun form. |

Bu PNG’ler tam tasarım referansıdır. Paketteki HTML, CSS ve Flutter kaynakları web indirmelerinin ve istemci marka bileşenlerinin çalışan örnekleridir. Uygulama ekranlarındaki yeni panel yerleşimleri hedef tasarımı gösterir. Üretim sistemine taşırken gerçek giriş, düğme, bağlantı, klavye odağı ve durum bileşenlerini kullan.

## Marka ve yerleşim

Kırmızı GO imzası ve tam UzemGO logosunun çevresinde kesintisiz beyaz yüzey bulunmalı. Web başlığında özgün saydam UzemGO dosyasını kullan. Ürün başlığında, tam ekran ImageGen tasarımından alınmış tek parça GO Bağlan görselini oranını koruyarak yerleştir. Uygulama başlığını sistem tercihi değiştiğinde de beyaz tut. Ana metin koyu füme, eylemler UzemGO mavisi #0056D2, cihaz bilgileri açık buz mavisi olabilir. Kırmızı #CD2227, marka imzası ve uzak imlecin vurgusudur.

Üç platformu temsil eden yarı saydam pencereleri masaüstünde giriş metninin yanında, telefonda indirme seçeneklerine yer bırakacak ölçekte kullan. Tam kompozisyonları ChatGPT Image ile üret. PIL ile harf ya da logo yerleştirme. Beş üretimin metinleri [üretim promptları dosyasında](tasarim/URETIM-PROMPTLARI.md) yer alıyor.

## Web indirmeleri

Örnek giriş dosyası `index.html`, stil dosyası `baglan.css`. Platform seçimi JavaScript kapalıyken de kullanılabilmeli. Masaüstünde ve telefonda Windows, macOS ve Android’i birlikte göster. Android’de “Diğer APK’lar” yerel bir açılır bileşen olsun ve klavyeyle kullanılsın. Dosyaların kaynakları:

| Platform | Kullanıcıya sunulan dosyalar | Doğrulama kaynağı |
| --- | --- | --- |
| Windows | Taşınabilir EXE ve kurulum için MSI. Birincil düğme mevcut UzemGO EXE adresini kullanır. | [Mevcut indirme adresi](https://godestek.uzemgo.com/baglan/GO-Baglan.exe) · [Windows sürümü](https://github.com/gurselveysel/rdgen/releases/tag/go-baglan-1) |
| macOS | Apple Silicon için aarch64 DMG, Intel Mac için x86_64 DMG. | [macOS sürümü](https://github.com/gurselveysel/rdgen/releases/tag/go-baglan-macos-1) |
| Android | ARM64 APK birincil, ARMv7 ve x86_64 APK diğer seçenekler. | [Android sürümü](https://github.com/gurselveysel/rdgen/releases/tag/go-baglan-android-1) |

Yeni paket yayımlandığında mimari ve dosya uzantısı eşleşmesine göre ilgili bağlantıyı güncelle. Ürün sayfasının mevcut yolu [godestek.uzemgo.com/baglan/](https://godestek.uzemgo.com/baglan/). Bu yolu sunan uygulama veya statik dizini yayın öncesi doğrula. GO Destek yönetim panelinin giriş ve yönlendirme davranışlarını koru.

## İstemci davranışları

Masaüstünde “Bu cihaz” ve “Bir cihaza bağlan” alanlarını aynı çalışma satırında, dar ekranda alt alta sun. “Bu Mac” metni macOS yüzeyine aittir. Cihaz kimliğini kopyalama ve tek kullanımlık parolayı yenileme eylemlerini uygun satırın sonuna yerleştir. Gerçek kimlik, parola görünürlüğü, geçici parola, kullanıcı onayı ve gerçek bağlantı durumu mevcut istemciden gelsin. Görsel referanstaki tire ve noktalar örnek verilerdir.

Yeni oturumda bağlantı geçmişi boşken kısa bir açıklama göster. Gerçek cihaz kaydı varsa listeyi yükle. Kurulum, izin isteme, giriş, hata ve oturum sonlandırma davranışlarını ilgili işletim sistemiyle uyumlu tut. Android’de klavye açıldığında “Bağlan” eylemi erişilebilir kalmalı. Kurulu sürümün ek sekme ve ayarlarına erişimi koru.

Masaüstü üretim deposu [gurselveysel/rdgen](https://github.com/gurselveysel/rdgen). Windows ve macOS akışları derleme sırasında RustDesk kaynağını ayrıca alır. Paket içindeki `desktop/apply_brand.py` ile `desktop/go_baglan_brand.dart` marka başlığını, boş durum görselini ve ilgili yerelleştirmeyi uygular. Android’in tam ekran görselini mobil istemci uyarlamasında referans al.

## Kabul ve teslim

1. 360, 390, 768 ve 1440 piksel genişlikte marka zeminini, bağlantı sıralamasını, taşmayı ve klavye odağını kontrol et.
2. Yedi indirme seçeneğini gerçek dosya adı ve mimarisiyle eşleştir. Ekran okuyucuda her hedef ayırt edilebilsin.
3. Windows ve macOS’ta yüksek DPI, açık/koyu sistem tercihi, boş/dolu geçmiş ve pencere daraltmayı dene. Android’de portre görünümü, klavye ve geri hareketini kontrol et.
4. Kaynak testlerini çalıştır. Yeni sürümü hedef sistemlerde derleyip açarak görsel kabul yap. Değişikliği ilgili PR’a ekle. Sonuçta tasarım referansı, doğrulanmış çalışma ve yayımlanmış sürüm durumunu ayrı ayrı bildir.

