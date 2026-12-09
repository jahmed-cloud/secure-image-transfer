# Secure image transfer and migration into Tier 0

How Tier 0 builds, stores and admits container images when every change needs two people and every privileged session runs on a PAW. Covers Azure DevOps agent and tooling images, Tier 2 to Tier 0 promotion, and a Tier 0 registry that no human can push to.

![Start page of the portal](docs/screenshots/01-start.png)

## Contents

- [What's inside](#whats-inside)
- [Screenshots](#screenshots)
- [Diagrams](#diagrams)
- [Files](#files)
- [Get the code](#get-the-code)
- [Run with Docker](#run-with-docker)
- [Support the Project](#support-the-project)
- [Credits](#credits)

## What's inside

`Secure-Image-Transfer-Portal.html` is a single page that works offline and makes no network requests. It covers:

- **Start here:** a decision helper. Does this image run Tier 0 pipeline jobs? Pick an answer to see its route into Tier 0.
- **The six questions:** the problems raised in the review, each with a short answer.
- **Target architecture:** interactive diagrams. Select a box, a control tag (C1–C14) or a numbered step, or press **Play flow** to walk the nine steps.
- **Tier 2 to Tier 0 promotion** and **Tier 0 registry:** how application images cross the tier boundary, and how the registry is locked down.
- **Agent images**, **pipeline controls** and **Terraform** for the Tier 0 registry, with a download.
- **Control register:** 14 controls for the target state, plus 4 that apply only if containerized agents stay. Track status and owners, filter, export to CSV or JSON, and import JSON. Everything is saved in your browser only.
- **Threat coverage**, **detection queries (KQL)**, **open decisions** and **sources**.
- Light, dark and system themes, and a layout that works on phones.

## Screenshots

| Interactive target architecture (step 7 of Play flow) | Control register |
|---|---|
| ![Target architecture diagram with step 7 highlighted](docs/screenshots/02-target-architecture.png) | ![Control register with status and owner fields](docs/screenshots/03-control-register.png) |

| Threat coverage in dark mode | Start page |
|---|---|
| ![Threat coverage matrix in dark mode](docs/screenshots/04-dark-mode.png) | ![Start page with the decision helper](docs/screenshots/01-start.png) |

## Diagrams

The three diagrams below are also in `flows/Tier0-Image-Flows.drawio`; open it in [diagrams.net](https://app.diagrams.net) to edit. Each box uses the official Azure service icon. In the portal, every box and tag is clickable.

### 1. Target state

![Tier 0 image supply chain: target state](flows/1-Target-state.png)

Agent and tooling images are built inside Tier 0 from pinned inputs. Application images from Tier 2 enter only through the promote job. The registry is reachable only through its private endpoint.

The numbered steps:

| Step | What happens |
|---|---|
| 1 | The engineer opens a PR from the PAW. |
| 2 | A different person reviews and approves the PR. |
| 3 | Merging to main runs the pipeline, which must extend the required template. |
| 4 | Pool and service connection checks run: branch control, required template, approval. |
| 5 | The second person approves the run. Self-approval is off. |
| 6 | Jobs run only on Tier 0 Managed DevOps Pools, each on a fresh VM. |
| 7 | Acquire verifies pinned inputs into the catalog. Build holds no write credentials. Publish pushes by digest and signs with the Key Vault key. |
| 8 | Tier 0 AKS pulls over the private endpoint and admits only Tier 0-signed digests. |
| 9 | Tier 2 application images reach Tier 0 only through the promote job, via the staging registry's second private endpoint. |

The dark tags on the diagram are these controls. **C** means a documented Microsoft capability; **L** means a design recommendation inferred from documented behaviour.

| ID | Type | Area | Control |
|---|---|---|---|
| C1 | L | People and devices | Tier 0 accounts sign in only from PAWs |
| C2 | C | Pipeline | Branch policy on main enforces a second reviewer |
| C3 | C | Pipeline | Checks on Tier 0 pools and the service connection |
| C4 | C, L | Build | Managed DevOps Pools: stateless, VNet-injected, no pool identity |
| C5 | L | Build | Internet egress and write credentials never share a job |
| C6 | L | Build | Every input pinned in reviewed source and verified |
| C7 | C, L | Identity | Push only through workload identity federation |
| C8 | C, L | Registry | Tier 0 registry locked to its private endpoint |
| C9 | C, L | Integrity | Sign with a Tier 0 key; deploy by digest |
| C10 | C, L | Integrity | Admission allows only Tier 0-signed digests |
| C11 | C, L | Integrity | Promotion gate for Tier 2 application images |
| C12 | L | People and devices | Azure DevOps admins are Tier 0 accounts |
| C13 | C | Operate | Registry and pipeline audit logs reach Sentinel |
| C14 | C, L | Operate | Per-subnet egress allowlists |

### 2. If agents stay on AKS

![Hardening pattern for containerized Azure DevOps agents](flows/2-Containerized-agents.png)

Managed DevOps Pools are the recommended route. If Azure DevOps agents keep running as pods, each pod serves one job: KEDA creates the pod, an init container registers the agent, the agent container runs the job, and a cleanup controller removes the registration when the pod exits. Image builds move to the Managed DevOps Pool. These four fixes apply:

| ID | Fix |
|---|---|
| A1 | Bake a pinned agent into the image |
| A2 | Keep the registration credential out of the job container |
| A3 | No Docker socket, no privileged pods |
| A4 | One job per pod, short-lived credentials |

### 3. Decision flow

![Which route does an image take into Tier 0?](flows/3-Decision-flow.png)

Classify the image first. An image that runs Tier 0 pipeline jobs is Tier 0 control plane, so it's built inside Tier 0. Only application images may come from Tier 2, and only through a Tier 0 gate.

```mermaid
flowchart TD
    start([Image for Tier 0]) --> q{Runs pipeline jobs?}
    q -- Yes --> agent[Agent image]
    q -- No --> app[App image]
    agent --> mdp[Managed DevOps Pools<br/>recommended]
    agent --> pods[Hardened pods<br/>fixes A1–A4]
    mdp --> build[Tier 0 build]
    pods --> build
    app --> t2[Tier 2 pipeline]
    t2 --> promote[Promote job]
    build --> acr[(Tier 0 ACR)]
    promote --> acr
    acr --> aks[Tier 0 AKS]
```

Every Tier 0 change follows the two-person rule, and Tier 0 accounts sign in only from PAWs.

## Files

- `Secure-Image-Transfer-Portal.html`: the interactive page.
- `flows/Tier0-Image-Flows.drawio`: editable diagrams, three pages (target state, containerized agents, decision flow).
- `flows/*.png`: picture of each diagram page.
- `docs/screenshots/`: the screenshots in this README.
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
