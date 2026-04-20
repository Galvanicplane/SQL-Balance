# =============================================================
#  SENARYO 3 - FAILOVER TETIKLEYICI
#  Bu script, Primary node'u kasitli olarak kapatip (cokturup),
#  Replica 1'i yeni Master (Primary) statüsüne yükseltir!
#  Pgpool bu durumu fark edip saniyeler icinde "Insert"leri
#  yeni Master olan Replica 1'e kaydirir.
# =============================================================

Write-Host "========================================" -ForegroundColor Red
Write-Host "  DIKKAT DIKKAT! FELAKET SENARYOSU!" -ForegroundColor Red
Write-Host "  Mevcut Primary Node Cokertilecek..." -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Red
Write-Host ""
Start-Sleep -Seconds 2

# 1. Primary konteynerini zorla durdur
Write-Host "[1/3] pg-primary durduruluyor (Çöktü!)..." -ForegroundColor Yellow
docker stop pg-primary | Out-Null
Write-Host "      -> PRIMARY KAPANDI!" -ForegroundColor DarkRed
Write-Host ""
Start-Sleep -Seconds 1

# 2. pg-replica-1'i yeni Master statüsüne terfi ettir (Yükselt / Promote)
Write-Host "[2/3] pg-replica-1 YENI MASTER olarak terfi ettiriliyor..." -ForegroundColor Cyan
docker exec -u 1001 pg-replica-1 bash -c "pg_ctl promote -D /bitnami/postgresql/data" | Out-Null
Write-Host "      -> pg-replica-1 ARTIK YAZMA KABUL EDEN YENI MASTER!" -ForegroundColor Green
Write-Host ""
Start-Sleep -Seconds 2

# 3. Bilgilendirme
Write-Host "[3/3] Failover Operasyonu Tamamlandi!" -ForegroundColor Green
Write-Host "      - pgpool durumu hemen algilayip yönlendirmeyi tazeleyecektir." -ForegroundColor White
Write-Host "      - INSERT dongün hata verip duraksadıysa şimdi yeni master'dan devam edecektir!" -ForegroundColor White
Write-Host ""
