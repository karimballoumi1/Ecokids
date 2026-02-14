@echo off
chcp 65001 >nul
echo ============================================================
echo   DEMARRAGE DU SERVEUR IA - AceGPT-7B
echo ============================================================
echo.

cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server

echo Verification de Python...
python --version
if %errorlevel% neq 0 (
    echo ERREUR: Python n'est pas installe ou pas dans le PATH
    pause
    exit /b 1
)

echo.
echo Verification du modele...
if not exist "C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\ggml-model-q5_k_m.gguf" (
    echo ERREUR: Le modele n'existe pas!
    echo Telechargez le modele AceGPT-7B-chat-GGUF
    pause
    exit /b 1
)
echo OK: Modele trouve

echo.
echo ============================================================
echo   DEMARRAGE DU SERVEUR...
echo ============================================================
echo.
echo Le serveur va se lancer sur http://0.0.0.0:8000
echo.
echo IMPORTANT: 
echo - Le chargement du modele prend 10-30 secondes
echo - Gardez cette fenetre ouverte!
echo - Pour arreter: Ctrl+C
echo.
echo ============================================================
echo.

python main.py

pause
