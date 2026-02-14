# Script PowerShell pour démarrer le serveur IA
# Encodage UTF-8 avec BOM pour les caractères spéciaux

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   DEMARRAGE DU SERVEUR IA" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Chemin du serveur
$serverPath = "C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server"
$mainPy = Join-Path $serverPath "main.py"

# Vérifier que le dossier existe
if (-not (Test-Path $serverPath)) {
    Write-Host "ERREUR: Le dossier du serveur n'existe pas!" -ForegroundColor Red
    Write-Host "Chemin attendu: $serverPath" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Appuyez sur une touche pour quitter..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Vérifier que main.py existe
if (-not (Test-Path $mainPy)) {
    Write-Host "ERREUR: Le fichier main.py n'existe pas!" -ForegroundColor Red
    Write-Host "Chemin attendu: $mainPy" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Appuyez sur une touche pour quitter..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Vérifier Python
Write-Host "Verification de Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "OK: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "ERREUR: Python n'est pas installe ou pas dans le PATH" -ForegroundColor Red
    Write-Host "Telechargez Python depuis: https://www.python.org/downloads/" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Appuyez sur une touche pour quitter..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Vérifier si le port 8000 est déjà utilisé
Write-Host ""
Write-Host "Verification du port 8000..." -ForegroundColor Yellow
$portInUse = Get-NetTCPConnection -LocalPort 8000 -ErrorAction SilentlyContinue
if ($portInUse) {
    Write-Host "ATTENTION: Le port 8000 est deja utilise!" -ForegroundColor Red
    Write-Host "Un serveur est peut-etre deja en cours d'execution." -ForegroundColor Yellow
    Write-Host ""
    $response = Read-Host "Voulez-vous continuer quand meme? (o/n)"
    if ($response -ne "o" -and $response -ne "O") {
        Write-Host "Arret du script." -ForegroundColor Yellow
        exit 0
    }
}

# Obtenir l'adresse IP locale
Write-Host ""
Write-Host "Obtention de l'adresse IP locale..." -ForegroundColor Yellow
$ipAddress = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*" -and $_.IPAddress -notlike "169.254.*"} | Select-Object -First 1).IPAddress
if ($ipAddress) {
    Write-Host "Adresse IP locale: $ipAddress" -ForegroundColor Green
    Write-Host ""
    Write-Host "IMPORTANT: Assurez-vous que cette adresse IP est configuree dans:" -ForegroundColor Yellow
    Write-Host "  lib/services/ai_service.dart" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host "ATTENTION: Impossible de determiner l'adresse IP locale" -ForegroundColor Red
}

# Changer de répertoire
Set-Location $serverPath

# Démarrer le serveur
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Demarrage du serveur FastAPI..." -ForegroundColor Green
Write-Host "Le serveur va se lancer sur http://0.0.0.0:8000" -ForegroundColor Green
Write-Host ""
Write-Host "IMPORTANT: Gardez cette fenetre ouverte!" -ForegroundColor Yellow
Write-Host "Pour arreter le serveur, appuyez sur Ctrl+C" -ForegroundColor Yellow
Write-Host ""
Write-Host "Une fois le serveur demarre, vous pourrez acceder a:" -ForegroundColor Cyan
Write-Host "  - Documentation API: http://$ipAddress:8000/docs" -ForegroundColor Cyan
Write-Host "  - Page d'accueil: http://$ipAddress:8000/" -ForegroundColor Cyan
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Lancer Python
try {
    python main.py
} catch {
    Write-Host ""
    Write-Host "ERREUR lors du demarrage du serveur!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Write-Host "Appuyez sur une touche pour quitter..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}
