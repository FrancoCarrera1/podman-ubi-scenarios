# Create a CA, a server certificate and an htpasswd file

Work in `/root/labs/10`.

1. Create a private **CA**: `certs/ca.key` and a self-signed `certs/ca.crt` (CA:TRUE).
2. Create a **server key and certificate** for the registry: `certs/server.key` and
   `certs/server.crt`, **signed by your CA**, with a `subjectAltName` that includes
   `DNS:localhost`. Modern clients (Go, so Podman too) ignore the CN; without a SAN the TLS
   handshake fails.
3. Create `auth/htpasswd` with a **bcrypt** entry for user `robot-ci`, using the password in
   `robot-ci.password`. You don't need `apache2-utils`: the UBI `httpd-24` image ships
   `htpasswd`, so run it with `--entrypoint htpasswd`.

<details><summary>Hint</summary>

- `openssl req -x509 -newkey rsa:4096 -nodes ... -addext basicConstraints=critical,CA:TRUE`
  makes the CA in one command.
- For the server: `openssl req -newkey ...` makes a CSR, then
  `openssl x509 -req -CA ca.crt -CAkey ca.key -extfile <(printf "subjectAltName=DNS:localhost")`
  signs it and adds the SAN.
- `htpasswd -B` = bcrypt, `-b` = password on the command line, `-n` = print to stdout.

Check your work:

```
openssl verify -CAfile /root/labs/10/certs/ca.crt /root/labs/10/certs/server.crt
openssl x509 -in /root/labs/10/certs/server.crt -noout -ext subjectAltName
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/10/certs
openssl req -x509 -newkey rsa:4096 -sha256 -days 365 -nodes \
  -keyout ca.key -out ca.crt -subj "/CN=Lab10 Root CA" \
  -addext basicConstraints=critical,CA:TRUE -addext keyUsage=critical,keyCertSign,cRLSign
openssl req -newkey rsa:2048 -sha256 -nodes \
  -keyout server.key -out server.csr -subj "/CN=localhost"
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
  -days 365 -sha256 -out server.crt \
  -extfile <(printf "subjectAltName=DNS:localhost,IP:127.0.0.1\nextendedKeyUsage=serverAuth\n")
openssl verify -CAfile ca.crt server.crt
podman run --rm --entrypoint htpasswd registry.access.redhat.com/ubi10/httpd-24 \
  -Bbn robot-ci "$(cat /root/labs/10/robot-ci.password)" > /root/labs/10/auth/htpasswd
cat /root/labs/10/auth/htpasswd
```

</details>
