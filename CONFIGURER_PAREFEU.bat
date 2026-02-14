@echo off
echo ============================================================
echo   CONFIGURATION DU PARE-FEU WINDOWS
echo ============================================================
echo.
echo Ce script doit etre execute en tant qu'ADMINISTRATEUR
echo.
echo Clic droit sur ce fichier ^> "Executer en tant qu'administrateur"
echo.
pause

netsh advfirewall firewall add rule name="FastAPI_AI_Server" dir=in action=allow protocol=TCP localport=8000

if %errorlevel% equ 0 (
    echo.
    echo ============================================================
    echo   SUCCES! Le port 8000 est maintenant autorise
    echo ============================================================
    echo.
) else (
    echo.
    echo ============================================================
    echo   ERREUR! Executez ce script en tant qu'administrateur
    echo ============================================================
    echo.
)

pause
