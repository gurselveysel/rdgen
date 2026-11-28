# GO Destek · UzemGO

Bu paket godestek.uzemgo.com ana alanındaki MeshCentral paneli için hazırlandı. Giriş ve cihaz ekranlarının tam sayfa tasarım referansları `tasarim/` klasöründedir. Uygulamada yazılar, cihaz adları ve gezinme öğeleri MeshCentral tarafından üretilir. Tasarımdaki boş cihaz listesi örnek bir durumdur.

## Tema dosyaları

`tema/styles/go-destek.css` klasik MeshCentral yönetim panelini ve giriş sayfasını biçimlendirir. `tema/scripts/go-destek.js` yerleşik `login2` formuna görünür etiketleri, başlığı ve GO Bağlan bağlantısını ekler. `tema/images/go-destek/` klasöründe orijinal marka dosyaları, cihaz çizimi ve yeni mavi stüdyo görseli bulunur.

## Easypanel üzerinden uygulama

1. `godestek` projesinde ana alan adını sunan MeshCentral servisini aç. Çalışan sürümü, klasik yönetim panelini, etkin giriş şablonunu ve kalıcı web özelleştirme dizinini doğrula. Varsayılan dizin `meshcentral-web/public/` olur. Alan adına özel bir web dizini tanımlıysa onu kullan. Ortak dizin birden çok kuruma hizmet veriyorsa değişikliği GO Destek alanına özgü tut.
2. Kalıcı dizindeki `styles/custom.css` dosyası varsa yedekle. `tema/images/go-destek/` klasörünü aynı hiyerarşiyle `public/images/go-destek/` altına kopyala. Var olan aynı adlı marka dosyalarını güncelliyorsan önce önceki sürümlerini sakla.
3. `public/styles/custom.css` yoksa `tema/styles/go-destek.css` içeriğiyle oluştur. Varsa GO Destek stilini sona **bir kez** ekle. Önceden kurulmuşsa eski GO Destek bloğunu güncelle. URL yolları styles klasörünü esas alır.
   `tema/scripts/go-destek.js` içeriğini `public/scripts/custom.js` dosyasında bir kez yükle. Önceden var olan betikleri koru. İlgili alanın `welcomeText` değeri “UzemGO destek ekibindeyseniz kurum hesabınızla oturum açın.” olmalıdır.
4. Ayrı bir oturumda giriş sayfasını, mevcut yönetici oturumunda Cihazlarım ve Hesabım görünümlerini yenile. Dosyaların ve yeni stilin gerçekten ana alan adından sunulduğunu kontrol et. İlk kez oluşturulan web özelleştirme dizini çalışan süreç tarafından tanınmıyorsa servis için planlı yeniden başlatma gerekebilir.
5. Canlı önizlemede dar ekranı, klavye odağını, oturum menüsünü, gerçek bir cihaz grubunu ve kurumda etkin olan ek oturum açma yöntemlerini kontrol et. Veri bulunmayan panelde örnek cihaz veya örnek sayı gösterme.

## Geri alma

Önceki `custom.css` ve `custom.js` sürümlerini ve önceki karşılama metnini geri yükle. Tema ilk kez eklenmişse GO Destek'e ait stil ve betiği kaldır. Önceden var olan marka dosyaları değiştirilmişse yedeklerini geri koy.
