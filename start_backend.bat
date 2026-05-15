@echo off
cd /d "%~dp0BACKEND_IMPLEMENTATION"
echo Starting Laravel dev server with CORS...
php -S 0.0.0.0:8000 -t . server.php
pause
