# Secure image transfer and migration into Tier 0

How Tier 0 builds, stores and admits container images when every change needs two people and every privileged session runs on a PAW.

## Files

- `Secure-Image-Transfer-Portal.html`: the interactive page. Works offline; makes no network requests.
- `flows/Tier0-Image-Flows.drawio`: editable diagrams, three pages (target state, containerized agents, decision flow).
- `flows/*.png`: picture of each diagram page.
- `Dockerfile`, `docker-compose.yml`: serve the page as a container.

## Run with Docker

```bash
docker compose up -d
```

Then open http://localhost:8080.

Or pull the published image:

```bash
docker pull docker.io/jahmedcloud/secure-image-transfer:latest
```

## Support the Project

If this is useful, please star the repository, or support further work through [GitHub Sponsors](https://github.com/sponsors/jahmed-cloud).

## Credits

Built by Junaid Ahmed — [jahmed.cloud](https://jahmed.cloud)
