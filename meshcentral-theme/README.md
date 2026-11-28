# GO Destek � UzemGO

Bu paket godestek.uzemgo.com ana alan�ndaki MeshCentral paneli i�in haz�rland�. Giri� ve cihaz ekranlar�n�n tam sayfa tasar�m referanslar� `tasarim/` klas�r�ndedir. Uygulamada yaz�lar, cihaz adlar� ve gezinme ��eleri MeshCentral taraf�ndan �retilir. Tasar�mdaki bo� cihaz listesi �rnek bir durumdur.

## Tema dosyalar�

`tema/styles/go-destek.css` klasik MeshCentral y�netim panelini ve `login` / `login2` giri� �ablonlar�n� bi�imlendirir. `tema/images/go-destek/` i�inde orijinal marka dosyalar� ve tam sayfa �izimlerden al�nan iki resim bulunur. Tema harici font, JavaScript veya a� hizmeti y�klemez.

## Easypanel �zerinden uygulama

1. `godestek` projesinde ana alan ad�n� sunan MeshCentral servisini a�. �al��an s�r�m�, klasik y�netim panelini, etkin giri� �ablonunu ve kal�c� web �zelle�tirme dizinini do�rula. Varsay�lan dizin `meshcentral-web/public/` olur. Alan ad�na �zel bir web dizini tan�ml�ysa onu kullan. Ortak dizin birden �ok kuruma hizmet veriyorsa de�i�ikli�i GO Destek alan�na �zg� tut.
2. Kal�c� dizindeki `styles/custom.css` dosyas� varsa yedekle. `tema/images/go-destek/` klas�r�n� ayn� hiyerar�iyle `public/images/go-destek/` alt�na kopyala. Var olan ayn� adl� marka dosyalar�n� g�ncelliyorsan �nce �nceki s�r�mlerini sakla.
3. `public/styles/custom.css` yoksa `tema/styles/go-destek.css` i�eri�iyle olu�tur. Varsa GO Destek stilini sona **bir kez** ekle. �nceden kurulmu�sa eski GO Destek blo�unu g�ncelle. URL yollar� styles klas�r�n� esas al�r.
4. Ayr� bir oturumda giri� sayfas�n�, mevcut y�netici oturumunda Cihazlar�m ve Hesab�m g�r�n�mlerini yenile. Dosyalar�n ve yeni stilin ger�ekten ana alan ad�ndan sunuldu�unu kontrol et. �lk kez olu�turulan web �zelle�tirme dizini �al��an s�re� taraf�ndan tan�nm�yorsa servis i�in planl� yeniden ba�latma gerekebilir.
5. Canl� �nizlemede dar ekran�, klavye oda��n�, oturum men�s�n�, ger�ek bir cihaz grubunu ve kurumda etkin olan ek oturum a�ma y�ntemlerini kontrol et. Veri bulunmayan panelde �rnek cihaz veya �rnek say� g�sterme.

## Geri alma

�nceki `custom.css` s�r�m�n� geri y�kle. Tema ilk kez eklenmi�se yaln�zca GO Destek stil blo�unu kald�r. �nceden var olan marka dosyalar� de�i�tirilmi�se yedeklerini geri koy.

