# =============================================================
#  SÜREKLİ OKUMA (SELECT) DÖNGÜSÜ
#  Bu script pgpool'a sadece "Okuma" istekleri gönderir.
#  Pgpool bu yükü otomatik olarak Replica'lara dağıtır.
# =============================================================

$counter = 1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SÜREKLI OKUMA (SELECT) DÖNGÜSÜ  " -ForegroundColor Cyan
Write-Host "  Yük: Pgpool üzerinden Replicas'lara " -ForegroundColor Cyan
Write-Host "  Çıkmak için CTRL+C                   " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

while ($true) {
    $timestamp = Get-Date -Format "HH:mm:ss"
    
    # Doğrudan test tablosundan yoğun okuma
    $query = "SELECT * FROM senaryo3_test ORDER BY id DESC LIMIT 20000;"

    Write-Host "[$timestamp] Okuma Istegi #$counter gonderiliyor..." -ForegroundColor Yellow
    
    # Ekranı yormamak ve hızı artırmak için çıktıyı gizliyoruz
    docker exec -e PGPASSWORD=mypassword pgpool psql -h 127.0.0.1 -p 5432 -U myuser -d mydb -t -c $query > $null 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  -> Başarılı: 20.000 satır okundu ve yük dağıtıldı." -ForegroundColor Green
    } else {
        Write-Host "[$timestamp] HATA: Okuma basarisiz (Failover gecisi bekleniyor)!" -ForegroundColor Red
    }
    
    $counter++
    Write-Host "" 
    Start-Sleep -Seconds 2
}
