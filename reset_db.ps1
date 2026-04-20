# =============================================================
#  reset_db.ps1
#  SADECE veritabani volume'larini sifirlar.
#  pgAdmin sunucu kayitlari VE sifreleri KORUNUR!
#
#  Kullanim: Senaryoyu bastan baslatmak istediginde calistir.
#  ASLA "docker compose down -v" kullanma — o pgAdmin'i de siler!
# =============================================================

Write-Host ""
Write-Host "============================================" -ForegroundColor Yellow
Write-Host "  VERITABANI SIFIRLAMA (pgAdmin korunur)  " -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "UYARI: Bu islem veritabani verilerini siler." -ForegroundColor Red
Write-Host "       pgAdmin sunucu kayitlari KORUNACAK." -ForegroundColor Green
Write-Host ""

# Konteynerleri durdur (pgAdmin haric)
Write-Host "Konteynerler durduruluyor..." -ForegroundColor Yellow
docker compose stop pg-primary pg-replica-1 pg-replica-2 pgpool

# Sadece DB volume'larini sil
Write-Host "Veritabani volume'lari siliniyor..." -ForegroundColor Yellow
docker volume rm sqlbalance_pg_primary_data   2>$null
docker volume rm sqlbalance_pg_replica_1_data 2>$null
docker volume rm sqlbalance_pg_replica_2_data 2>$null

# Yeniden baslat
Write-Host "Konteynerler yeniden baslatiliyor..." -ForegroundColor Yellow
docker compose up -d

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host "  Sistem yeniden baslatildi!               " -ForegroundColor Green
Write-Host "  pgAdmin kayitlari korundu.               " -ForegroundColor Green
Write-Host "  Veritabani temiz (SQL yuklenebilir)       " -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
