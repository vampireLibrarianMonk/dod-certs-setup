#!/usr/bin/env bash
set -Eeuo pipefail

### -----------------------------
### CONFIGURATION
### -----------------------------
CYBERMIL_URL="https://www.cyber.mil/pki-pke/document-library"
CERT_DIR="/usr/local/share/ca-certificates/dod"
FIREFOX_DB="$(ls -d $HOME/.mozilla/firefox/*.default-release)"

echo "===================================================="
echo "  DoD CAC + DoD PKI Certificate Installer"
echo "===================================================="
echo
echo "Enter the DoD PKCS#7 Bundle Version (example: 5.14):"
read -r DOD_VERSION

if [[ -z "$DOD_VERSION" ]]; then
    echo "ERROR: Version number required."
    exit 1
fi

echo "Using PKI CA Certificate Bundles: PKCS#7 for DoD PKI Only - Version $DOD_VERSION"
echo

### -----------------------------
### 1. CREATE CERT DIRECTORY
### -----------------------------
sudo mkdir -p "$CERT_DIR"
cd "$CERT_DIR"

### -----------------------------
### 2. DOWNLOAD BUNDLE (USER-PLACED FILE)
### -----------------------------
echo "Please download the PKCS#7 DoD bundle manually from:"
echo "  $CYBERMIL_URL"
echo "Select: PKI CA Certificate Bundles: PKCS#7 for DoD PKI Only - Version $DOD_VERSION"
echo
echo "Place it here and name it: dod_pki_v${DOD_VERSION}.p7b"
echo "Press ENTER when ready."
read -r _

if [[ ! -f "dod_pki_v${DOD_VERSION}.p7b" ]]; then
    echo "ERROR: File dod_pki_v${DOD_VERSION}.p7b not found!"
    exit 1
fi

### -----------------------------
### 3. CONVERT PKCS#7 → PEM
### -----------------------------
echo "Extracting PEM certificates..."
openssl pkcs7 -inform DER -print_certs \
    -in "dod_pki_v${DOD_VERSION}.p7b" \
    -out dod-all.pem

### -----------------------------
### 4. SPLIT CERTIFICATES
### -----------------------------
echo "Splitting certificates..."
sudo csplit -s -z dod-all.pem '/-----BEGIN CERTIFICATE-----/' '{*}'
for f in xx*; do sudo mv "$f" "$f.crt"; done

### -----------------------------
### 5. UPDATE SYSTEM TRUST STORE
### -----------------------------
echo "Updating CA trust..."
sudo update-ca-certificates

### -----------------------------
### 6. ENABLE CAC MIDDLEWARE
### -----------------------------
echo "Installing CAC middleware..."
sudo apt install -y opensc pcscd
sudo systemctl enable --now pcscd

### -----------------------------
### 7. CONFIGURE FIREFOX PKCS#11 MODULE
### -----------------------------
echo "Registering OpenSC PKCS#11 module in Firefox..."
modutil -dbdir "sql:$FIREFOX_DB" \
  -add "OpenSC" \
  -libfile /usr/lib/x86_64-linux-gnu/pkcs11/opensc-pkcs11.so || true

### -----------------------------
### 8. OPTIONAL: CONFIGURE CITRIX
### -----------------------------
if [[ -d /opt/Citrix/ICAClient ]]; then
    echo "Configuring Citrix Workspace CAC integration..."
    sudo ln -sf /usr/lib/x86_64-linux-gnu/pkcs11/opensc-pkcs11.so \
        /opt/Citrix/ICAClient/keystore/cacerts/opensc-pkcs11.so

    sudo cp "$CERT_DIR"/*.crt /opt/Citrix/ICAClient/keystore/cacerts/
    sudo /opt/Citrix/ICAClient/util/ctx_rehash

    sudo tee /usr/share/applications/wfica.desktop > /dev/null << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Citrix Workspace
Comment=Citrix ICA Client
Exec=/opt/Citrix/ICAClient/wfica %f
TryExec=/opt/Citrix/ICAClient/wfica
Icon=/opt/Citrix/ICAClient/icons/receiver.png
Terminal=false
Categories=Network;RemoteAccess;
MimeType=application/x-ica;
EOF
    sudo update-desktop-database
    xdg-mime default wfica.desktop application/x-ica
fi

echo
echo "===================================================="
echo "   DoD CAC + DoD Certificates Installed Successfully"
echo "===================================================="
echo "Test CAC at:"
echo "  https://webmail.apps.mil"
echo "  https://safe.apps.mil"
echo "  https://mypay.dfas.mil"
echo
