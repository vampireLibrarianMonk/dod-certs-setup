# DoD CAC + DoD Certificate Installation on Ubuntu 22.04+  
### Using PKI CA Certificate Bundles: PKCS#7 for DoD PKI Only — Version #.##

This guide provides a known-working, fully reproducible process for installing:

- DoD Root & Intermediate Certificates  
- CAC Authentication Support (OpenSC + pcscd)  
- Firefox PKCS#11 Smartcard Module  
- Optional: Citrix Workspace CAC integration  

All instructions are for Ubuntu 22.04 or later.

---

# 1. DoD PKCS#7 Certificate Source (Official)

The DoD CA bundles are obtained from:

**https://www.cyber.mil/pki-pke/document-library/**

Use the following download entry:

> **PKI CA Certificate Bundles: PKCS#7 for DoD PKI Only — Version #.##**

This provides the full DoD PKI chain in a single PKCS#7 bundle (.p7b).

---

# 2. Installation Script

The script `install_dod_cac.sh` performs:

- Download of the DoD PKCS#7 bundle via user-supplied version  
- Extraction of individual certificates  
- Installation into `/usr/local/share/ca-certificates/dod/`  
- Ubuntu trust store update  
- Firefox smartcard PKCS#11 module registration  
- CAC middleware validation  
- Optional Citrix CAC configuration  

Run:

```bash
chmod +x install_dod_cac.sh
sudo ./install_dod_cac.sh
```

---

# 3. Diagnostics Script

The script `diagnostics_dod_cac.sh` checks:

- CAC reader detection  
- pcscd status  
- PKCS#11 module presence  
- Firefox NSS integration  
- DoD certificate installation  
- Citrix keystore (optional)  
- CRL endpoint availability  

Run:

```bash
chmod +x diagnostics_dod_cac.sh
./diagnostics_dod_cac.sh
```

---

# 4. Firefox Smartcard Configuration

The installer automatically configures Firefox to load:

```
/usr/lib/x86_64-linux-gnu/pkcs11/opensc-pkcs11.so
```

You can manually verify:

**Firefox → Settings → Privacy & Security → Security Devices**

Look for:

```
OpenSC Smartcard Framework
```

---

# 5. Testing CAC

Test CAC at:

- https://webmail.apps.mil  
- https://mypay.dfas.mil  
- https://safe.apps.mil  
- https://idco.dmdc.osd.mil  

You should be prompted with certificate selection and PIN entry.

---

# 6. Optional Citrix CAC Support

If Citrix Workspace App is installed, the installer will:

- Link OpenSC into ICAClient keystore  
- Install DoD certs into Citrix keystore  
- Create ICA launcher  
- Register MIME handler  

Citrix testing:

- Log into your DoD VDI portal  
- Launch a desktop or application  
- Citrix should prompt for CAC PIN  

---

# 7. Uninstall Instructions

Remove DoD certs:

```bash
sudo rm -r /usr/local/share/ca-certificates/dod
sudo update-ca-certificates
```

Remove Firefox PKCS#11 module:

```bash
modutil -dbdir sql:$HOME/.mozilla/firefox/*.default-release -delete "OpenSC"
```

---

# 8. Notes

- The PKCS#7 DoD bundle is updated periodically.  
- Replace `Version #.##` with the latest available version.  
- Scripts were designed for repeatable, automated DoD/Linux deployments.

---

# End of README
