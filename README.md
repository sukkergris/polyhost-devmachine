# polyhost-devmachine

A Debian-based development machine and devcontainer setup for local software work, container-heavy workflows, and .NET/Node-based development from a reproducible environment.

## What this repo provides

- A Dockerized Debian 13 base image tuned for developer tooling
- A VS Code devcontainer configuration for a root-based workflow
- Preinstalled tooling for:
  - .NET SDK and runtimes
  - Node.js via nvm
  - Git, Docker-friendly utilities, build tools, and SSH support
  - VS Code-adjacent developer setup for a local machine bootstrap
- Task-based automation for building and pushing the image

## Repository layout

- [build/Dockerfile.debian](build/Dockerfile.debian) — the base image definition
- [build/push-with-retry.sh](build/push-with-retry.sh) — multi-arch (amd64 + arm64) buildx push
- [.devcontainer/debian/devcontainer.json](.devcontainer/debian/devcontainer.json) — devcontainer entry point
- [Taskfile.yml](Taskfile.yml) — common build and sync tasks
- [docs/README.md](docs/README.md) — project notes and operational gotchas
- [docs/registry-configuration.md](docs/registry-configuration.md) — registry/tag configuration guide

## Prerequisites

- Docker with buildx (on Linux: containerd image store enabled, for multi-arch builds)
- VS Code with the Dev Containers extension
- Git
- [Task](https://taskfile.dev) — on Arch: `sudo pacman -S go-task` (binary is `go-task`)
  - The image installs Task as `task` and symlinks it to `go-task`, so a VS Code setting
    `"taskfile": { "path": "go-task" }` from the Arch host also works inside the container.
- For `task push` on Linux: QEMU for arm64 emulation — on Arch:
  `sudo pacman -S qemu-user-static qemu-user-static-binfmt`
  (Docker Desktop on macOS has this built in)

## Quick start

1. Clone the repo.
2. Open the folder in VS Code.
3. Reopen in the dev container when prompted.
4. Or build the image locally:

```bash
task build
```

## Build and publish

The image namespace, repository name, and tag are configured in [build/.env](build/.env).

Images are published by [.github/workflows/publish.yml](.github/workflows/publish.yml),
which builds natively on amd64 and arm64 runners and pushes one multi-arch tag.
Bump `IMAGE_TAG` in `build/.env`, then push a version tag:

```bash
git tag -a v0.0.1 -m "v0.0.1" && git push --follow-tags
```

It can also be started manually from the Actions tab (`workflow_dispatch`).
Requires repo secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`.

`task push` does the same locally, but arm64 runs under QEMU and is slow.

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening an issue or pull request.

## Security

Please review [SECURITY.md](SECURITY.md) before reporting a vulnerability.

## License

This project is licensed under the MIT License. See [LICENSE.md](LICENSE.md).
