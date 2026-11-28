# GO Bağlan | Claude için uygulama promptu

Bu metni ve yanındaki dosyaları birlikte kullan. UzemGO’nun uzaktan destek ürünü GO Bağlan için indirme sayfasını ve masaüstü istemcisinin ilk ekranını kurumsal kimliğe uygun hale getir. Sonuç, destek görevlisi telefondayken bilgisayarında doğru işlemi ilk bakışta bulabilen bir veli, öğrenci veya personel için çalışmalı.

## 1 · Kaynakları doğrula

Görsel kararları aşağıdaki üç tam ekran ImageGen tasarımından al. PNG dosyaları üretildikleri çözünürlükte teslim edilmiştir. Genel bakışta ve dar ekranda denetim için ilkin bu görselleri aç.

| Uygulama yüzeyi | Tam ekran kaynak |
| --- | --- |
| Masaüstü tarayıcı, 1536 × 1024 | [İndirme sayfası](tasarim/web-masaustu.png) |
| Telefon tarayıcısı, 887 × 1774 | [Mobil indirme sayfası](tasarim/web-mobil.png) |
| Windows istemcisi, 1536 × 1024 | [Masaüstü uygulaması](tasarim/windows-uygulama.png) |

- Web adresi https://godestek.uzemgo.com/baglan/ . Mevcut sayfayı masaüstü ve dar mobil genişlikte aç. Sunucunun hangi uygulama veya statik dizinden bu yolu sunduğunu doğrula. Alan adındaki yönetim paneli ile indirme sayfasının ayrı sorumlulukları olabileceğini dikkate al.
- Chrome’da incelenen canlı sayfada ana düğme https://godestek.uzemgo.com/baglan/GO-Baglan.exe adresine gidiyor. Bu kalıcı adresi birincil indirme hedefi olarak koru. Görülen sayfada Windows taşınabilir sürümü, kimliği paylaşma, “Kabul et” ile oturumu açma ve uygulamayı kapatarak bitirme açıklamaları bulunuyor. MSI bağlantısı GitHub’daki mevcut sürüm varlığından geliyor.
- Masaüstü üretim deposu https://github.com/gurselveysel/rdgen . Windows ve macOS üretim akışları RustDesk kaynaklarını çalışma sırasında ayrı bir checkout ile alır. Bu paketteki masaüstü uyarlaması bu adımı dikkate alır.
- Mevcut tüm indirme hedeflerini, platform ve mimari etiketlerini, doğrudan dosya indirmelerini ve varsa uygulamayı açan bağlantıları kaydet. Yayımlanmış Windows paketlerinin referans adresleri örnek sayfada bulunur. Dağıtım sırasında çalışan güncel hedefleri esas al. Canlıda sunulan macOS, Android ve diğer seçenekleri koru. Bir platform dosyası doğrulanmışsa onu göster.
- Canlı sayfanın kaynağı farklı bir depoda veya barındırma panelindeyse doğruladığın yerde düzenle. Bu paketteki `index.html` ile `baglan.css` bağımsız açılabilen bir uygulama örneğidir. Yönetim panelinin giriş ekranı ve /baglan/ yolunun yönlendirmeleri kendi işlevlerini sürdürmeli.

## 2 · Marka varlıkları ve karakteri

| Dosya | Kullanım |
| --- | --- |
| assets/uzemgo-logo.png | UzemGO’nun orijinal, sloganlı, saydam ana marka logosu. Açık zemindeki web başlığı. |
| assets/go-imza.png | Tek başına kullanılan kurumsal kırmızı GO simgesinin özgün kaynağı. |
| assets/go-baglan-baslik.png | Tam sayfa tasarımından alınmış tek parça ürün başlığı. Web ve masaüstünde erişilebilir adı “GO Bağlan”. |
| assets/go-baglan.ico | 16–256 piksel aralığında 10 çözünürlük taşıyan uygulama simgesi ve favicon. |
| assets/go-tray.ico | Windows bildirim alanı için tek çözünürlüklü 32 piksel sürüm. |
| assets/destek-izometrik.png | ChatGPT Image ile hazırlanmış 1536 × 1024, saydam kaynak illüstrasyon. Teslim ZIP’inde. |
| assets/cihazlar-web.png ve assets/cihazlar-mobil.png | İlgili tam sayfa tasarımından alınmış web illüstrasyonları. |
| assets/cihazlar-uygulama.png ve assets/destek-kucuk.png | Açık temada tam uygulama tasarımından alınan illüstrasyon, koyu temada saydam sürüm. |

Ana marka görselindeki baskın renkler UzemGO mavisi #0056D2 ve GO kırmızısı #CD2227. Birincil eylem ve klavye odağı mavi, metin koyu lacivert, geniş zeminler beyaz veya çok açık mavi olsun. GO imzasının biçimini ve renk geçişini özgün dosyadan koru. Görsel oranları sabit kalsın. Markadaki sloganı dosyanın içinden kullan. Arayüz metinleri HTML veya Flutter bileşeni olarak çizilsin. Ana ekranda tek baskın eylem yer alsın. İzometrik yaklaşımı illüstrasyona uygula. Kimlik ve parola alanları sade ve yüksek kontrastlı olsun.

## 3 · Web düzeni

Üstte UzemGO marka imzası ve “Nasıl bağlanırım?” bağlantısı yer alsın. Giriş bölümünde kırmızı GO imzası ile “Bağlan”, “Uzaktan destek alın.” başlığı, iki cümleyi geçmeyen açıklama ve görünür bir platform indirme düğmesi kullan. İzometrik masaüstü–dizüstü görselini geniş ekranda sağa, telefonda birincil düğmenin altına yerleştir. Kullanıcı mevcut diğer platformları da kolayca bulabilsin.

Görev adımları “Uygulamayı açın”, “Kimliğinizi paylaşın” ve “Oturuma katılın” şeklinde ilerlesin. Arayüzde hitap “siz” olsun. Mümkün olan yerlerde “ID” yerine “cihaz kimliği” kullan. Destek bekleyen kullanıcıdan web formunda parola isteme. Örnek sayfanın temel işlevleri JavaScript kapalıyken de çalışır. Bu özelliği koru.

## 4 · Masaüstü istemcisi

- Yan panelde tam ekran referansındaki tek parça GO Bağlan başlığını kullan. Yüksek ekran ölçeklerinde oranı ve okunurluğu koru. Kimlik ve parola alanlarını gerçek uygulama durumuna bağla.
- Üst başlık “Bu cihaz”, hedef alanının ipucu “Karşı cihazın kimliği”, birincil bağlantı düğmesi “Bağlan” olsun. Kimlik ve tek kullanımlık parola ayrı işlevler olarak tanınsın. Kopyalama, parola yenileme ve seçenek menülerini mevcut işleyicilerine bağlı tut.
- Son bağlantılar sekmesi boşken üzgün yüz yerine küçük izometrik çizimi ve “Henüz bağlantı yok. Bağlandığınız cihazlar burada görünür.” metnini göster. Alan daraldığında çizimi gizleyip metni koru. Cihaz kaydı varken mevcut kayıt listesini göster.
- Kurulum uyarısında hangi Windows işleminin kurulum gerektirebileceğini yalın dille açıkla. Kur düğmesi mevcut kurulum işlemini başlatsın.
- Bu paketin desktop/apply_brand.py ve desktop/go_baglan_brand.dart dosyaları ile iki generator iş akışındaki GO Bağlan adımlarını incele. Görsel değişiklikleri yalnız GO Bağlan adına sahip masaüstü üretimlerine uygula. Güncellenmiş kod zaten mevcutsa ikinci kez ekleme. Farklı bir RustDesk sürümünde kaynak eşleşmesi değişmişse ilgili bileşeni o sürümde bul ve derlemede doğrula.
- Oturum onayı, tek kullanımlık parola, sunucu/relay yapılandırması ve mevcut erişim izinleri kendi işleyişini sürdürsün. Ekran görüntüsü, örnek veri, hata mesajı ve günlüklerde gerçek cihaz kimliği veya parola kullanma.

## 5 · Tam sayfa görsellerinin üretimi

Her yüzeyi ChatGPT Image ile kendi en-boy oranında, tek seferde tam ekran olarak üret. Masthead veya pencere çubuğu, GO Bağlan başlığı, gezinme, form alanları, düğmeler, izometrik sahne ve alt bölüm aynı kompozisyonda yer almalı. Özgün UzemGO ve GO dosyalarını referans olarak ver. Ekran üzerinde görünen Türkçe metinleri üretim promptuna tam olarak yaz. Masaüstünde cihazlar sağda, telefonda indirme eyleminin altında yer alsın. Windows ekranında örnek kimliği tirelerle, örnek parolayı noktalarla göster. Üretimde kullanılan üç metnin tamamı [burada](tasarim/URETIM-PROMPTLARI.md).

Yayına hazırlarken başlıktaki harf biçimleri ImageGen dosyasından gelsin. Erişilebilir HTML ve Flutter bileşenleri gerçek tıklama, klavye odağı, kimlik girişi ve durum güncellemelerini yönetsin. Referanstaki iki görünen sekmeye ek olarak kurulu istemcinin desteklediği diğer sekme ve seçeneklere de erişim sağla.

## 6 · Kabul ve teslim

1. 360, 390, 768 ve 1440 pikselde web düzenini, klavyeyle gezinmeyi ve görünür odağı kontrol et. Düğme metni ve üst başlık taşmamalı. İndirme adımlarına giden bağlantıyı dene.
2. Windows’ta %100, %150 ve %200 ölçeklerde pencere simgesi, görev çubuğu, yan panel, boş ve dolu son bağlantılar listesini kontrol et. macOS’ta açık/koyu görünümü, Dock ve Retina simgesini kontrol et.
3. Var olan testleri çalıştır. Örnek EXE veya MSI dosyalarının gerçekten indirme hedefine ulaştığını doğrula. Windows ve macOS paketlerini kendi üretim ortamlarında derle. Yayıma alınacak her platformda paket adı, mimari ve indirme bağlantısını kontrol et.
4. Ayrı bir dalda okunabilir değişiklikler ve bir PR hazırla. Sürümün dağıtım hedefi doğrulandığında mevcut yayın sürecini kullan. Teslimde PR adresini, test edilen gerçek sürümleri, yayımlanmış URL’yi ve varsa doğrulanamayan adımı belirt. Yayıma çıkmış sonuç ile önizlemeyi açıkça adlandır.

