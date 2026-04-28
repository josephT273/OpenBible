# setup_keystore.ps1 — Generate Android release keystore and key.properties
# Run once after cloning: .\setup_keystore.ps1

$ErrorActionPreference = "Stop"

$KeystoreFile = "android\app\release.keystore"
$KeyPropertiesFile = "android\key.properties"

Write-Host "=== OpenBible Android Keystore Setup ===" -ForegroundColor Cyan

$KeyAlias     = Read-Host "Key alias       [openbible]"
if (-not $KeyAlias) { $KeyAlias = "openbible" }

$KeyPassword   = Read-Host "Key password    (min 6 chars)" -AsSecureString
$KeyPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($KeyPassword))

$StorePassword = Read-Host "Store password  (min 6 chars)" -AsSecureString
$StorePasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($StorePassword))

$DnameCN = Read-Host "Your name       [OpenBible Dev]"
if (-not $DnameCN) { $DnameCN = "OpenBible Dev" }

$DnameO = Read-Host "Organization    [OpenBible]"
if (-not $DnameO) { $DnameO = "OpenBible" }

$DnameC = Read-Host "Country code    [US]"
if (-not $DnameC) { $DnameC = "US" }

# Find keytool (bundled with JDK)
$keytool = Get-Command keytool -ErrorAction SilentlyContinue
if (-not $keytool) {
    # Try common JDK paths
    $candidates = @(
        "$env:JAVA_HOME\bin\keytool.exe",
        "C:\Program Files\Java\jdk*\bin\keytool.exe",
        "C:\Program Files\Eclipse Adoptium\*\bin\keytool.exe"
    )
    foreach ($c in $candidates) {
        $found = Get-Item $c -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) { $keytool = $found.FullName; break }
    }
    if (-not $keytool) {
        Write-Error "keytool not found. Ensure JDK is installed and JAVA_HOME is set."
        exit 1
    }
}

& $keytool -genkeypair `
    -v `
    -keystore $KeystoreFile `
    -alias $KeyAlias `
    -keyalg RSA `
    -keysize 2048 `
    -validity 10000 `
    -storepass $StorePasswordPlain `
    -keypass $KeyPasswordPlain `
    -dname "CN=$DnameCN, O=$DnameO, C=$DnameC"

# Write key.properties
@"
storePassword=$StorePasswordPlain
keyPassword=$KeyPasswordPlain
keyAlias=$KeyAlias
storeFile=app/release.keystore
"@ | Set-Content -Path $KeyPropertiesFile -Encoding UTF8

Write-Host ""
Write-Host "✅ Keystore created at: $KeystoreFile" -ForegroundColor Green
Write-Host "✅ key.properties written to: $KeyPropertiesFile" -ForegroundColor Green
Write-Host ""
Write-Host "⚠️  Ensure these are in .gitignore:" -ForegroundColor Yellow
Write-Host "   android/key.properties"
Write-Host "   android/app/release.keystore"
Write-Host ""
Write-Host "Now run: flutter build apk --release" -ForegroundColor Cyan
