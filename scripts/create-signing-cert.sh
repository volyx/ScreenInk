#!/bin/sh
# Creates a self-signed code-signing certificate in the login keychain, for local builds only.
# macOS ties the Accessibility permission to an app's signature. An ad-hoc signature changes with
# every build, so each rebuild loses the permission; one certificate keeps it. Safe to run again.
set -eu
NAME="ScreenInk Local Signing"
KEYCHAIN=$(security login-keychain | sed 's/^ *"//; s/"$//')

if security find-certificate -c "$NAME" "$KEYCHAIN" >/dev/null 2>&1; then
  echo "✓ \"$NAME\" is already in $KEYCHAIN"
  exit 0
fi

umask 077
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cat > "$TMP/cert.conf" <<CONF
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = $NAME
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
CONF
/usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 3650 \
  -config "$TMP/cert.conf" -keyout "$TMP/key.pem" -out "$TMP/cert.pem" 2>/dev/null
# The password only protects the temporary file on its way into the keychain.
PASS=$(/usr/bin/openssl rand -hex 16)
/usr/bin/openssl pkcs12 -export -name "$NAME" -inkey "$TMP/key.pem" -in "$TMP/cert.pem" \
  -out "$TMP/cert.p12" -passout "pass:$PASS"
# Only codesign may use the key without asking.
security import "$TMP/cert.p12" -k "$KEYCHAIN" -P "$PASS" -T /usr/bin/codesign >/dev/null
echo "✓ Added \"$NAME\" to $KEYCHAIN"
echo "If macOS asks whether codesign may use the key, choose Always Allow."
