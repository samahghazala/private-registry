# Private Docker Registry & Kubernetes (CRI-O) Integration

A quick-start lab guide for deploying a private **Docker Registry (`registry:2`)** with `htpasswd` authentication and configuring a **Kubernetes (CRI-O)** cluster to securely pull images from it.

---

## Lab Architecture

| Machine | Hostname | IP Address | Role |
| :--- | :--- | :--- | :--- |
| **Machine A** | `privatereg` | `192.168.56.23` | Private Docker Registry (`port 5001`) |
| **Machine B** | `master01` / `worker02` | `192.168.56.20` (control plane) | Kubernetes cluster using CRI-O |

## Prerequisites

* **Machine A (`privatereg`):** Docker and Docker Compose installed.
* **Machine B (Kubernetes Cluster):** Running Kubernetes cluster using **CRI-O** as the container runtime, with `kubectl` configured on `master01`.
* Network connectivity between the Kubernetes nodes and `192.168.56.23:5001`.

---

## Setup Overview

For the complete step-by-step commands and YAML/TOML configurations, see [`private-registry.md`](./private-registry.md).

1. **Deploy the Registry (Machine A):**
   * Generate `htpasswd` credentials using `httpd:2.4`.
   * Run `registry:2` on port `5001` via Docker Compose.
   * Add `192.168.56.23:5001` to `/etc/docker/daemon.json` under `insecure-registries` and restart Docker.
   * Login, tag, and push a test `busybox` image (`192.168.56.23:5001/my-busybox:v1`).

2. **Integrate with Kubernetes (Machine B):**
   * Create a `docker-registry` pull secret (`private-registry-secret`) on `master01`.
   * Add an insecure registry entry in `/etc/containers/registries.conf.d/private-registry.conf` on worker node(s) and restart `crio`.
   * Verify by deploying a test pod (`registry-test`) referencing `imagePullSecrets`.

---

## Quick Verification Commands

```bash
# On Machine A (privatereg): verify registry API
curl -u admin:admin123 http://localhost:5001/v2/

# On Machine B (master01): check test pod status and clean up
kubectl get pod registry-test
kubectl describe pod registry-test
kubectl delete pod registry-test
```

## Security Note

> This lab configuration uses **HTTP (insecure registry)** and sample credentials (`admin` / `admin123`) for local testing only. For production use, enable TLS certificates in `docker-compose.yml`, remove `insecure = true` from Docker/CRI-O configs, and avoid committing real credentials to version control.
