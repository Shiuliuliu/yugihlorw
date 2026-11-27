@echo off
chcp 65001 >nul
title YU-GI-OH ONLINE - SHOP SERVER DOC LAP [Port 8082]
color 0B
cls

cd /d "%~dp0"

echo ===================================================================
echo        YU-GI-OH ONLINE - CHAY RIENG LE SHOP SERVER [PORT 8082]
echo ===================================================================
echo.

echo [1/2] Dang tat tien trinh Shop Server cu tren Port 8082 (neu co)...
powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort 8082 -State Listen -ErrorAction SilentlyContinue | Where-Object { $_.OwningProcess -gt 4 } | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue }" >nul 2>&1

echo [2/2] Dang khoi chay yugioh_shop_server.py tren Port 8082...
echo.
python yugioh_shop_server.py

echo.
echo [THONG BAO] Shop Server da dung. Nhan phim bat ky de dong cua so...
pause
