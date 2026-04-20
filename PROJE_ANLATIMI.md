# 🚀 PostgreSQL Yük Dengeleme ve Failover Projesi

Bu proje, modern ve dayanıklı (resilient) veritabanı mimarilerinin nasıl çalıştığını uygulamalı olarak gösteren bir sistemdir. Tüm altyapı Docker ile izole olarak çalışmakta ve dışarıdan müdahalelere (çökmelere) karşı kendini koruyabilmektedir.

## 🏗️ Kullanılan Teknolojiler ve Mimarisi

Sistem toplam 5 ana Docker servisinden oluşur:

1. **pg-primary (Master Veritabanı):** Sistemin ana merkezidir. Okuma yapabilir ama asıl görevi **YAZMA (Insert/Update/Delete)** işlemlerini karşılamaktır.
2. **pg-replica-1 & pg-replica-2 (Yedek Veritabanları):** Primary'nin birebir kopyalarıdır. İçlerine yazma yapılamaz (Read-Only). Görevleri Primary'den gelen değişimleri anında kopyalamak ve Pgpool'dan gelen **OKUMA (Select)** yüklerini paylaşmaktır.
3. **pgpool (Load Balancer / Yük Dengeleyici):** Sistemin beynidir. Kullanıcılar veya uygulamalar doğrudan veritabanlarına değil, Pgpool'a bağlanır.
   - *Yazma İsteklerini (Insert)* doğrudan Master'a gönderir.
   - *Okuma İsteklerini (Select)* ise Master ve Replicas arasında paylaştırır (Böylece sistem performansı 3 kata çıkar).
   - *Failover:* Master sunucu çökerse bunu anlar ve Master'ı otonom olarak devre dışı bırakır.
4. **pgadmin (İzleme ve Yönetim Arayüzü):** Tüm veritabanlarının saniyedeki sorgu sayısını (Tuples In/Out) ve sağlığını görsel olarak izlememizi sağlayan araçtır.

---

## 🎬 Proje Sunumu (Senaryo) Adımları

Videoda veya sunumda adım adım şunları yapmalısın:

### 1. Hazırlık ve İzleme (PgAdmin)
- Konteynerleri `docker compose up -d` ile ayağa kaldır. (Zaten ayakta)
- Tarayıcıdan `localhost:8080` adresine girip PgAdmin'i aç.
- 4 adet Server'ı (Pgpool, Primary, Replica 1, Replica 2) arayüzde `Dashboard` sekmesinde yan yana diz. 

### 2. Yük Dengeleme (Load Balancing) Testi
- **Yazma Başlatımı:** Terminalde `.\scenario3_loop_insert.ps1` dosyasını çalıştır. 
  - *Ne göreceksin?* PgAdmin'de sadece PRIMARY sunucunun "Tuples In" (Mavi) grafiği fırlayacak. Diğerleri boş kalacak (Çünkü yazmalar sadece master'a gider).
- **Okuma Başlatımı:** Yeni bir terminal açıp `.\scenario3_loop_select.ps1` dosyasını çalıştır.
  - *Ne göreceksin?* Replica 1 ve Replica 2 sunucularının "Tuples Out" grafiği inanılmaz bir şekilde zirve yapacak. Çünkü Pgpool ağır okuma yükünü yedeklere dağıtarak Master'ı rahatlattı!

### 3. Çöküş ve Kurtarma (Failover) Testi
- Sunumun en can alıcı noktası: Master sunucusu yanarsa/fişi çekilirse ne olur?
- Yeni bir terminal aç ve şu komutu çalıştır: `.\scenario3_failover_trigger.ps1`
- **Neler Olacak (Açıklama):** 
  1. Script, Primary sunucunun gücünü kesecek (Kasıtlı çökme).
  2. Arka planda okuma-yazma döngüleri bir saniyeliğine takılacak ve hata verecek.
  3. Script, Replica 1'e girip ona **"Yeni Kral Sensin (Promote)"** komutunu verecek.
  4. Pgpool durumu anında fark edip, artık çöken Primary yerine tüm YAZMA işlemlerini Replica 1'e yönlendirmeye başlayacak.
- **PgAdmin'de Ne Göreceksin?** Primary'nin grafiği tamamen kapanırken, saniyeler içinde Replica 1'in "Tuples In" (Yazma yükü) uyanacak ve sistemi tek başına sırtlayıp devam ettirecek! Sistem müşteriye hiç hissettirmeden kurtarıldı.

---

## 🧹 Temizlik ve Sistemi Sıfırlamak İçin
Eğer sunumdan önce sistemi temiz ve hatasız başlangıç haline döndürmek istersen:
- `.\reset_db.ps1` komutunu çalıştır. 
- Bu script verileri siler, sistemi ilk açıldığı haline getirir ama senin PgAdmin içindeki hazır kayıtlarını *asla bozmaz*. Canlı gösterim öncesi her zaman bu komutla prova yapabilirsin.
