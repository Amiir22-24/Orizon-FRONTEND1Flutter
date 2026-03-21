@echo off
cd /d "%~dp0BACKEND_IMPLEMENTATION"
echo Starting Laravel dev server with CORS...
php -S localhost:8000 -t . server.php
pause
