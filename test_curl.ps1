$body = @{
    prompt = "Bonjour"
    stream = $true
} | ConvertTo-Json

Write-Host "Envoi de la requête avec stream=true..." -ForegroundColor Cyan
Write-Host "Body: $body" -ForegroundColor Yellow

$response = Invoke-WebRequest -Uri "http://192.168.1.17:8000/chat" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body

Write-Host "`nStatus: $($response.StatusCode)" -ForegroundColor Green
Write-Host "Content-Type: $($response.Headers['Content-Type'])" -ForegroundColor Yellow
Write-Host "`nResponse:" -ForegroundColor Cyan
Write-Host $response.Content
