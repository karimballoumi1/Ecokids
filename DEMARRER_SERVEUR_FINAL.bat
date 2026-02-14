@echo off
chcp 65001 >nul
echo ============================================================
echo   SERVEUR IA - VERSION FINALE (Mode Debug)
echo ============================================================
echo.

cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server

echo Verification de Python...
python --version
if %errorlevel% neq 0 (
    echo ERREUR: Python n'est pas installe
    pause
    exit /b 1
)

echo.
echo Verification du modele...
if not exist "C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\ggml-model-q5_k_m.gguf" (
    echo ERREUR: Le modele n'existe pas!
    pause
    exit /b 1
)
echo OK: Modele trouve

echo.
echo ============================================================
echo   DEMARRAGE DU SERVEUR (Mode Debug avec logs detailles)
echo ============================================================
echo.
echo Backend: ctransformers
echo Modele: AceGPT-7B-chat-GGUF
echo Mode: Debug (logs detailles)
echo.
echo IMPORTANT: 
echo - Le chargement prend 10-30 secondes
echo - Gardez cette fenetre ouverte!
echo - Pour arreter: Ctrl+C
echo.
echo ============================================================
echo.

python main_debug.py

pause
