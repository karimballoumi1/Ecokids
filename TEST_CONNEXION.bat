@echo off
chcp 65001 >nul
echo ============================================================
echo   DIAGNOSTIC DE CONNEXION - SERVEUR IA
echo ============================================================
echo.

echo [1/5] Verification du serveur local...
curl -s http://localhost:8000/ >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ Serveur accessible localement
) else (
    echo ✗ ERREUR: Serveur non accessible localement
    echo   → Demarrez le serveur: python main_ctransformers.py
    pause
    exit /b 1
)
echo.

echo [2/5] Verification de l'adresse IP...
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /C:"IPv4" ^| findstr "192.168"') do (
    set IP=%%a
    set IP=!IP: =!
)
echo Adresse IP WiFi: %IP%
echo.

echo [3/5] Verification du port 8000...
netstat -ano | findstr :8000 | findstr LISTENING >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ Port 8000 en ecoute
) else (
    echo ✗ ERREUR: Port 8000 non accessible
    pause
    exit /b 1
)
echo.

echo [4/5] Verification du pare-feu...
netsh advfirewall firewall show rule name="FastAPI_AI_Server" >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ Regle pare-feu existe
) else (
    echo ⚠ ATTENTION: Regle pare-feu non trouvee
    echo   → Executez CONFIGURER_PAREFEU.bat en administrateur
)
echo.

echo [5/5] Test de connexion externe...
echo Testez depuis votre telephone:
echo.
echo    http://%IP%:8000/
echo.
echo Ouvrez cette URL dans le navigateur de votre telephone
echo.

echo ============================================================
echo   RESUME
echo ============================================================
echo.
echo Serveur local: ✓ Fonctionne
echo Adresse IP: %IP%
echo Port: 8000
echo.
echo PROCHAINES ETAPES:
echo 1. Testez http://%IP%:8000/ dans le navigateur du telephone
echo 2. Si ca ne marche pas, configurez le pare-feu
echo 3. Redemarrez l'application Flutter
echo.

pause
