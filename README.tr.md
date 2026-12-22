<p align="center"><img src="./Jerboa.gif" width="170" alt="Jerboa el sallıyor, parşömende süreyi gösteriyor ve kalplerle gülümsüyor"></p>

<h1 align="center">Jerboa Focus</h1>
<p align="center">Mac’inde sana eşlik eden bir çöl faresi ve Pomodoro sayacı<br>SwiftUI · AppKit · İngilizce ve Türkçe · MIT</p>
<p align="center">
  <strong><a href="https://github.com/Ertugrul-01/JerboaFocus/raw/refs/heads/main/JerboaFocus-macOS-arm64.zip">Mac için Jerboa Focus’u indir (.zip)</a></strong><br>
  Sürüm 1.0.0 · Apple Silicon · macOS 14 ve üzeri · 7,4 MB<br>
  <a href="README.md">English guide</a>
</p>

Başta ben ders çalışırken küçük bir çöl faresi ekranımda gezsin istedim. Sonra fark ettim ki gözüm sürekli ona kayıyor. O yüzden Jerboa artık sen nereye bırakırsan orada duruyor. İstersen boşta gezinmesini açabilirsin.

Çalışmaya başlayınca Jerboa eline bir parşömen alıyor. Paneli kapatsan bile kalan süreyi notlarının hemen yanında görebiliyorsun. Molada da Jerboa biraz kestiriyor.

## Kurulum

1. [Mac uygulamasını indir](https://github.com/Ertugrul-01/JerboaFocus/raw/refs/heads/main/JerboaFocus-macOS-arm64.zip) ve `JerboaFocus-macOS-arm64.zip` dosyasına çift tıklayarak arşivi aç.
2. `JerboaFocus.app` dosyasını **Uygulamalar** klasörüne sürükle ve oradan aç.

Uygulama yerel olarak imzalandı ve Apple’ın noter onayından geçmedi. macOS uygulamayı engellerse [kaynak kodundan derleyebilirsin](#derleme-ve-test). Bu paket macOS 14 veya üzeri yüklü Apple Silicon işlemcili Mac’lerde çalışır. Henüz Windows veya Intel Mac sürümü yok.

Jerboa Focus ilk açılışta İngilizce. Türkçeye geçmek için **Settings → Jerboa → Türkçe** yolunu izle. Uygulama seçimini hatırlar.

## İlk çalışma turu

1. Sayaca tıkla, kaç dakika çalışacağını yaz ve **Enter** tuşuna ya da **Odaklan** düğmesine bas. Çalışma süresi 1–180 dakika olabilir. Mola süresine tıklayıp 1–60 dakika yazabilirsin.
2. Jerboa’yı istediğin yere sürükle. Otomatik gezinme başlangıçta kapalıdır. Sayacı menü çubuğunda da görebilirsin.
3. Jerboa’ya tıklayarak duraklat, devam et veya turu bitir. Erken bitirsen de çalıştığın süre kaydolur. Paneli açmak için menü çubuğundaki süreye tıkla.
4. **İstatistik** ekranından son yedi günü ve ders dağılımını incele. **Ayarlar** bölümünden ders ekle, dili değiştir, günlük hedefi, sesi ve tepkileri ayarla.

| Kısayol | İşlev |
| --- | --- |
| Odak sekmesinde boşluk | Başlat, duraklat veya devam et |
| ⌘M | Jerboa’yı göster veya gizle |
| ⌘0 | Paneli aç |
| ⌘, | Ayarları aç |
| ⌘Q | Çalışmayı duraklat ve çık |

## Arkadaşlık

Odaklandığın her dakika bir yem kazandırır. Sağ üstteki kalbe tıklayarak ilerlemeni görebilir, turlar arasında açılan tepkileri oynatabilirsin. Molalar ve duraklatmalar sayılmaz. Bir gün ara verdiğinde günlük seri sıfırlanır, arkadaşlık seviyen korunur.

| Toplam süre | Seviye | Yeni tepkiler |
| --- | --- | --- |
| Başlangıç | Tanışma | Sev, Cesaret ver, Selam ver |
| 25 dk | Arkadaş | Öpücük |
| 90 dk | Dost | Çak bir pati |
| 5 sa | Yol arkadaşı | Yıldız dansı |
| 15 sa | Can dostu | Kalp yağmuru |

## Gizlilik

Jerboa Focus çevrimdışı çalışır. Dersler, günlük toplamlar, sayaç ve dikkat dağıtan uygulama listesi `~/Library/Application Support/JerboaFocus/data.json` dosyasında kalır. Dil, konum, görünürlük ve gezinme tercihlerini macOS saklar.

Uygulama tepkileri açıksa Jerboa odak sırasında öndeki uygulamanın kimliğini listenle karşılaştırır. Sayaç durmaz. Hareket geçmişi tutmaz, ekran içeriği veya tarayıcı sekmelerini okumaz. Bu kontrolü **Uygulama değişince tepki ver** ayarından kapatabilirsin.

## Derleme ve test

Xcode Command Line Tools ve güncel macOS SDK yüklü bir Mac’te proje klasöründen şu komutları çalıştır. Harici paket gerekmez.

```sh
bash test.sh
bash build.sh
open build/JerboaFocus.app
```

## Lisans

Kod, görseller, animasyon ve belgeler, katkıda bulunanların sahip olduğu haklar kapsamında [MIT lisansıyla](LICENSE) paylaşılır. Kod yapay zekâ desteğiyle geliştirildi. Çizimler yapay zekâyla üretildi. Tanıtım animasyonu uygulamanın kendi karelerinden oluşturuldu.
