# Private Docker Registry Setup & Kubernetes Integration

This guide walks through deploying a private Docker Registry (with basic `htpasswd` authentication) on a dedicated VM (`privatereg` at `192.168.56.23`) and configuring a Kubernetes cluster using **CRI-O** to pull images from it.

---

## Lab Overview

| Machine | Hostname | IP Address | Role |
| :--- | :--- | :--- | :--- |
| **Machine A** | `privatereg` | `192.168.56.23` | Private Docker Registry (`port 5001`) |
| **Machine B** | `master01` / `worker02` | `192.168.56.20` (control plane) | Kubernetes cluster using CRI-O |

---

## Machine A: Private Registry Setup (`privatereg`)

### 1. Create Directories & Generate Authentication Credentials

Create the working directories and generate an `htpasswd` file using the `httpd:2.4` container:

```bash
mkdir -p ~/private-registry/{auth,data}
cd ~/private-registry
ls

docker run --entrypoint htpasswd httpd:2.4 -Bbn admin admin123 > auth/htpasswd
```

### 2. Create `docker-compose.yml`

Create `~/private-registry/docker-compose.yml`:

```yaml
services:
  registry:
    image: registry:2
    restart: always
    ports:
      - "5001:5000"
    environment:
      REGISTRY_AUTH: htpasswd
      REGISTRY_AUTH_HTPASSWD_REALM: Registry Realm
      REGISTRY_AUTH_HTPASSWD_PATH: /auth/htpasswd
      # Uncomment these lines once you have your SSL certificates (.crt and .key)
      # REGISTRY_HTTP_TLS_CERTIFICATE: /certs/domain.crt
      # REGISTRY_HTTP_TLS_KEY: /certs/domain.key
    volumes:
      - ./registry_data:/var/lib/registry
      - ./auth:/auth
      # - ./certs:/certs
```

### 3. Start the Registry & Verify

```bash
docker compose up -d
curl -u admin:admin123 http://localhost:5001/v2/
```

Expected output:

```json
{}
```

### 4. Configure Docker Daemon for Insecure Registry

Open or create `/etc/docker/daemon.json` on `privatereg`:

```bash
sudo nano /etc/docker/daemon.json
```

Add the registry IP and port under `insecure-registries`:

```json
{
  "insecure-registries": ["192.168.56.23:5001"]
}
```

Save and exit (`Ctrl+O`, `Enter`, `Ctrl+X`), then restart Docker:

```bash
sudo systemctl restart docker
```

### 5. Login, Tag, and Push a Test Image

```bash
# 1. Login to your private registry
docker login 192.168.56.23:5001 -u admin -p admin123

# 2. Pull, tag, and push busybox
docker pull busybox:latest
docker tag busybox:latest 192.168.56.23:5001/my-busybox:v1
docker push 192.168.56.23:5001/my-busybox:v1
```

---

## Machine B: Kubernetes Cluster Integration

### 1. Create the Registry Secret (`master01`)

Create a `docker-registry` secret so Kubernetes can authenticate when pulling images:

```bash
kubectl create secret docker-registry private-registry-secret \
  --docker-server=192.168.56.23:5001 \
  --docker-username=admin \
  --docker-password=admin123 \
  --docker-email=admin@example.local
```

### 2. Configure CRI-O for Insecure Registry (`worker02` / Worker Nodes)

Run the following on the worker node(s) where pods will be scheduled:

```bash
# 1. Create the CRI-O registry configuration file
sudo mkdir -p /etc/containers/registries.conf.d/
sudo tee /etc/containers/registries.conf.d/private-registry.conf <<'EOF'
[[registry]]
location = "192.168.56.23:5001"
insecure = true
EOF

# 2. Restart CRI-O
sudo systemctl restart crio
```

### 3. Test Pulling from the Private Registry (`master01`)

Deploy a test pod referencing the private image and `imagePullSecrets`:

```bash
kubectl run registry-test \
  --image=192.168.56.23:5001/my-busybox:v1 \
  --overrides='{
    "spec": {
      "imagePullSecrets": [{"name": "private-registry-secret"}],
      "command": ["sh", "-c", "echo Hello from private registry! && sleep 3600"]
    }
  }'
```

Verify the pod status and clean up:

```bash
kubectl get pod registry-test
kubectl describe pod registry-test
kubectl delete pod registry-test
```

---

## Security Note

> This lab uses **HTTP (insecure registry)** and sample credentials (`admin` / `admin123`). For production environments, enable TLS certificates in `docker-compose.yml`, remove `insecure = true` from CRI-O/Docker configs, and avoid committing real credentials to version control.
# 2. Restart CRI-O on worker02
sudo systemctl restart crio


vagrant@master01:~$ kubectl run registry-test \
>   --image=192.168.56.23:5001/my-busybox:v1 \
>   --overrides='{
>     "spec": {
>       "imagePullSecrets": [{"name": "private-registry-secret"}],
>       "command": ["sh", "-c", "echo Hello from private registry! && sleep 3600"]
>     }
>   }'
pod/registry-test created
 kubectl get pod registry-test
 kubectl describe pod registry-test
  kubectl delete pod registry-test
