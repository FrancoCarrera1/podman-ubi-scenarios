#!/bin/bash
c=/root/labs/10/certs; h=/root/labs/10/auth/htpasswd
for f in ca.crt ca.key server.crt server.key; do
  [ -s "$c/$f" ] || { echo "$c/$f is missing"; exit 1; }
done
openssl x509 -in "$c/ca.crt" -noout -ext basicConstraints 2>/dev/null | grep -q 'CA:TRUE' \
  || { echo "ca.crt is not a CA certificate (needs basicConstraints CA:TRUE)"; exit 1; }
openssl verify -CAfile "$c/ca.crt" "$c/server.crt" >/dev/null 2>&1 \
  || { echo "server.crt is not signed by ca.crt (openssl verify -CAfile ca.crt server.crt)"; exit 1; }
openssl x509 -in "$c/server.crt" -noout -ext subjectAltName 2>/dev/null | grep -q 'DNS:localhost' \
  || { echo "server.crt has no subjectAltName DNS:localhost"; exit 1; }
[ "$(openssl x509 -in "$c/server.crt" -noout -pubkey | openssl sha256)" = \
  "$(openssl pkey -in "$c/server.key" -pubout | openssl sha256)" ] \
  || { echo "server.key does not match server.crt"; exit 1; }
grep -Eq '^robot-ci:\$2[aby]\$' "$h" 2>/dev/null \
  || { echo "$h needs a bcrypt (\$2y\$...) entry for robot-ci (htpasswd -B)"; exit 1; }
echo "CA, server certificate (SAN localhost) and bcrypt htpasswd look good"
