# =============================================================
#  SÜREKLİ YAZMA (INSERT) DÖNGÜSÜ
#  Bu script pgpool üzerinden sürekli yazma işlemi yapar.
#  INSERT'ler Pgpool tarafından SADECE Primary (Master) node'a gider.
# =============================================================

$counter = 1

Write-Host "========================================" -ForegroundColor Magenta
Write-Host "  SÜREKLİ YAZMA (INSERT) DÖNGÜSÜ  " -ForegroundColor Magenta
Write-Host "  Yük: Sadece PRIMARY (Master) Sunucuya  " -ForegroundColor Magenta
Write-Host "  Çıkmak için CTRL+C                   " -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta
Write-Host ""

# Önce test tablosunu oluştur
Write-Host "Veritabanına ilk bağlantı sağlanıyor ve tablo oluşturuluyor..." -ForegroundColor White
docker exec -e PGPASSWORD=mypassword pgpool psql -h 127.0.0.1 -p 5432 -U myuser -d mydb -c "CREATE TABLE IF NOT EXISTS senaryo3_test (id SERIAL PRIMARY KEY, veri TEXT, inserted_at TIMESTAMPTZ DEFAULT NOW());" > $null 2>&1

Write-Host "Tablo hazır. Durmaksızın yazma döngüsü başlıyor...`n" -ForegroundColor Green

while ($true) {
    $timestamp = Get-Date -Format "HH:mm:ss"
    $veri = "eklenen_veri_$counter"
    
    # Trafiği yükseltmek için saniyede 400 satır ekliyoruz
    $query = "INSERT INTO senaryo3_test (veri) SELECT '$veri' || '_' || i FROM generate_series(1, 400) AS i;"
    
    Write-Host "[$timestamp] YAZMA İsteği #$counter gönderiliyor..." -ForegroundColor Magenta
    
    docker exec -e PGPASSWORD=mypassword pgpool psql -h 127.0.0.1 -p 5432 -U myuser -d mydb -t -c $query > $null 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  -> Başarılı: 400 kayıt Master'a eklendi." -ForegroundColor White
    } else {
        Write-Host "[$timestamp] HATA: Yazma başarısız! Primary kapalı, Failover bekleniyor..." -ForegroundColor Red
    }
    
    $counter++
    Write-Host ""
    Start-Sleep -Seconds 3
}
