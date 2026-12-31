@echo off
title WhatsApp bridge for Claude - keep this window open
cd /d "%~dp0whatsapp-bridge"
echo First time: a QR code appears below. On your phone open WhatsApp ^> Settings ^> Linked devices ^> Link a device and scan it.
echo Keep this window open (you can minimise it). Claude can read WhatsApp only while it is running.
echo.
whatsapp-bridge.exe
pause
