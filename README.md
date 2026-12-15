# Wisecow on Kubernetes

Containerised and deployed the Wisecow app (https://github.com/nyrahul/wisecow) on Kubernetes, with a GitHub Actions CI/CD pipeline and TLS.

## What's in this repo

| Path | Purpose |
|---|---|
| `wisecow.sh` | The Wisecow app: a shell script that serves a cow with a random quote on port 4499 |
| `Dockerfile` | Builds the container image; runs as a non-root user |
| `k8s/deployment.yaml` | Runs 2 replicas of the app |
| `k8s/service.yaml` | Exposes the pods inside the cluster on port 80 |
| `k8s/ingress.yaml` | Serves the app over HTTPS at wisecow.local using a TLS secret |
| `.github/workflows/ci-cd.yaml` | Builds and pushes the image, then deploys it |
| `scripts/` | Bash scripts for Problem Statement 2 |

## Run it locally

```bash
docker build -t wisecow .
docker run --rm -p 4499:4499 wisecow
curl http://127.0.0.1:4499
```

## Deploy to Kubernetes (kind)

```bash
kind create cluster --name wisecow
kubectl apply -f k8s/
kubectl port-forward svc/wisecow 8080:80
```

## CI/CD

- **build job** (GitHub-hosted runner): builds the image and pushes it to GitHub Container Registry, tagged `latest` and with the commit ID.
- **deploy job** (self-hosted runner on my laptop): updates the manifest with the new image tag, applies `k8s/` and waits for the rollout to finish.

The deploy job runs on my laptop because the `kind` cluster is local.

## TLS

A self-signed certificate is stored as a Kubernetes secret (`wisecow-tls`). Traefik handles HTTPS in front of the app and passes plain HTTP to the pods.

```bash
curl -vk --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443
```

## Scripts

### Application health checker (`scripts/health_check.sh`)
Takes a URL, prints UP or DOWN from the HTTP status code, and exits 0 or 1.

```bash
./scripts/health_check.sh http://127.0.0.1:8080
```

### Log file analyzer (`scripts/log_analyzer.sh`)
Reads a web server log and prints total requests, the number of 404 errors, the top pages and the top IP addresses. `scripts/sample_access.log` is sample data I wrote for testing.

```bash
./scripts/log_analyzer.sh scripts/sample_access.log
```

## Problems I solved

1. **The app hung inside the container.** `curl` connected but got no reply. `docker logs` showed "No fortunes found": the quotes package (`fortunes-min`) was not installed, because I had used `--no-install-recommends`. Installing it fixed the problem.
2. **The workflow failed on YAML errors.** A missing space made the `deploy:` job the wrong indentation, and a command containing `image: ` was read as a YAML key. I fixed the indentation and used `run: |` for the command.
3. **The Helm install of Traefik failed.** The chart rejected the `service.type` setting. I installed it with the default values, which work with `kubectl port-forward`.

## Notes

- The TLS certificate is self-signed, so browsers and `curl` warn about it (`-k` skips the check). It is for demonstration, not production.
- The cluster is a local `kind` cluster, so the deploy job needs my self-hosted runner to be running.
- The private key is kept outside the repository, and `.gitignore` blocks `*.key`, `*.crt` and `*.pem` files.
- `scripts/sample_access.log` is made-up test data.

## Screenshots

![Container response](screenshots/docker-run.png)
![Pods running](screenshots/pods.png)
![Green pipeline runs](screenshots/actions.png)
![TLS handshake](screenshots/tls.png)
![Health checker](screenshots/health-check.png)
![Log analyzer](screenshots/log-analyzer.png)
