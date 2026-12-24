cd C:\dev\car_care_server
$env:GEMINI_API_KEY = (Get-Content cle.txt -Raw).Trim()
$env:MODEL = "gemini-3.5-flash-lite,gemini-flash-lite-latest,gemini-3.1-flash-lite"
node server.js
