#!/usr/bin/env bash
set -Eeuo pipefail

echo "=============================================="
echo "  DoD CAC / PKI Diagnostics for Ubuntu"
echo "=============================================="

### 1. pcscd
echo "[1] Checking pcscd service..."
systemctl is-active pcscd && echo "pcscd: OK" || echo "pcscd: NOT RUNNING"

### 2. CAC Reader
echo "[2] Checking CAC reader..."
pcsc_scan -n >/dev/null 2>&1 && echo "CAC Reader Detected" || echo "CAC Reader NOT detected"

### 3. PKCS#11 library
echo "[3] Checking PKCS#11 module..."
test -f /usr/lib/x86_64-linux-gnu/pkcs11/opensc-pkcs11.so \
    && echo "PKCS#11 library present" || echo "PKCS#11 library missing!"

### 4. Firefox PKCS#11 registration
echo "[4] Checking Firefox PKCS#11 module..."
FF_DB=$(ls -d ~/.mozilla/firefox/*.default-release)
modutil -list -dbdir "sql:$FF_DB" | grep -q OpenSC \
    && echo "Firefox PKCS#11 Module: OK" \
    || echo "Firefox PKCS#11 Module: NOT REGISTERED"

### 5. DoD certs installed?
echo "[5] Checking DoD certificates..."
test -d /usr/local/share/ca-certificates/dod && ls /usr/local/share/ca-certificates/dod/*.crt \
    && echo "DoD certs installed" || echo "DoD certs NOT installed"

### 6. Citrix integration (optional)
echo "[6] Checking Citrix CAC..."
if [[ -d /opt/Citrix/ICAClient ]]; then
    test -f /opt/Citrix/ICAClient/keystore/cacerts/opensc-pkcs11.so \
        && echo "Citrix PKCS#11 link OK" \
        || echo "Citrix PKCS#11 link missing!"

    echo "Citrix cert store:"
    ls /opt/Citrix/ICAClient/keystore/cacerts | grep crt || true
else
    echo "Citrix not installed. Skipping."
fi

### 7. CRL endpoint
echo "[7] Checking DISA CRL accessibility..."
curl -I -m 5 https://crl.gds.disa.mil >/dev/null 2>&1 \
    && echo "CRL endpoint reachable" || echo "CRL endpoint BLOCKED"

echo "=============================================="
echo "Diagnostics Complete."
echo
