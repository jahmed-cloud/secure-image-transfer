# Secure image transfer and migration into Tier 0

How Tier 0 builds, stores and admits container images when every change needs two people and every privileged session runs on a PAW.

## Files

- `Secure-Image-Transfer-Portal.html`: the interactive page. Works offline; makes no network requests.
- `flows/Tier0-Image-Flows.drawio`: editable diagrams, three pages (target state, containerized agents, decision flow).
- `flows/*.png`: picture of each diagram page.
- `Dockerfile`, `docker-compose.yml`: serve the page as a container.
- `.github/workflows/docker-publish.yml`: builds the image and publishes it to GitHub Container Registry.

## Get the code

```bash
git clone https://github.com/jahmed-cloud/secure-image-transfer.git
```

Or open `Secure-Image-Transfer-Portal.html` straight in a browser; it needs no server.

## Run with Docker

The image is published to two registries, for `linux/amd64` and `linux/arm64`. Both serve the page on port 8080 as a non-root user.

From GitHub Container Registry:

```bash
docker pull ghcr.io/jahmed-cloud/secure-image-transfer:latest
docker run -d --name secure-image-transfer -p 8080:8080 ghcr.io/jahmed-cloud/secure-image-transfer:latest
```

From Docker Hub:

```bash
docker pull docker.io/jahmed22/secure-image-transfer:latest
docker run -d --name secure-image-transfer -p 8080:8080 docker.io/jahmed22/secure-image-transfer:latest
```

Then open http://localhost:8080.

With Docker Compose (builds from this folder, or pulls the image if you remove `build: .`):

```bash
docker compose up -d
```

## Support the Project

If this is useful, please [star the repository](https://github.com/jahmed-cloud/secure-image-transfer), or support further work through [GitHub Sponsors](https://github.com/sponsors/jahmed-cloud).

## Credits

Built by Junaid Ahmed — [jahmed.cloud](https://jahmed.cloud)
