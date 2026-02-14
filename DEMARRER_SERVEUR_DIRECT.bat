@echo off
chcp 65001 >nul
echo ============================================================
echo   SERVEUR IA - CONNEXION DIRECTE AU MODELE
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
echo Verification de ctransformers...
python -c "import ctransformers" 2>nul
if %errorlevel% neq 0 (
    echo ctransformers n'est pas installe. Installation en cours...
    pip install ctransformers
    if %errorlevel% neq 0 (
        echo ERREUR: Impossible d'installer ctransformers
        pause
        exit /b 1
    )
    echo OK: ctransformers installe
) else (
    echo OK: ctransformers deja installe
)

echo.
echo ============================================================
echo   DEMARRAGE DU SERVEUR...
echo ============================================================
echo.
echo Backend: ctransformers (connexion directe)
echo Modele: AceGPT-7B-chat-GGUF
echo.
echo IMPORTANT: 
echo - Le chargement du modele prend 10-30 secondes
echo - Gardez cette fenetre ouverte!
echo - Pour arreter: Ctrl+C
echo.
echo ============================================================
echo.

python main_ctransformers.py

pause
