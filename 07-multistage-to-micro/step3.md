# Move the image as an OCI archive

Sometimes an image has to go somewhere without a registry: an air-gapped site, a CI artifact, or an attachment to
a security review. `podman save` writes an image to a tarball and `podman load` reads it back.
Use the vendor-neutral **OCI layout** (`--format oci-archive`), the format registries
and tools like skopeo and Harbor's importers understand.

1. Save `localhost/hello07:1.0` as an OCI archive to **`/root/labs/07/hello07-1.0.oci.tar`**.
   Look inside it with `tar -tf`. You should see `oci-layout`, `index.json` and `blobs/sha256/...`.
2. Pretend you're on a new host: remove the `hello07` container **and** the image
   `localhost/hello07:1.0`.
3. `podman load` the archive, then start the container **`hello07`** again on port **8700**.

<details><summary>Hint</summary>

The image can't be removed while a container uses it: `podman rm -f hello07` first.

After loading, check that the name came back as `localhost/hello07:1.0`.
The OCI archive stores the name in `index.json` as the annotation `org.opencontainers.image.ref.name`.
If you ever load an unnamed image, `podman tag IMAGE_ID NEWNAME` fixes that.

```
tar -xOf /root/labs/07/hello07-1.0.oci.tar index.json | jq
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/07
podman save --format oci-archive -o /root/labs/07/hello07-1.0.oci.tar localhost/hello07:1.0
tar -tf /root/labs/07/hello07-1.0.oci.tar | head
# Simulate the "other machine": remove the container and the image, then load the archive
podman rm -f -t 0 hello07
podman rmi localhost/hello07:1.0
podman load -i /root/labs/07/hello07-1.0.oci.tar
podman images --filter reference='localhost/hello07'
podman run -d --name hello07 -p 8700:8080 localhost/hello07:1.0
sleep 1
curl -s http://localhost:8700/
```

</details>
