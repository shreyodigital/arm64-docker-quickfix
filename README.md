# Docker on Windows ARM64: Quick Fix

Find out which of your Docker images will run under emulation on an Arm laptop (Snapdragon X, Surface Pro, Apple Silicon), plus sane WSL 2 settings and a 2-page cheat sheet for Docker on Windows on Arm.

On Arm, any image without a `linux/arm64` variant silently runs under QEMU emulation. Nothing warns you. Builds and tests just get several times slower.

## Usage

```bash
curl -O https://raw.githubusercontent.com/shreyodigital/arm64-docker-quickfix/main/check-arch.sh
chmod +x check-arch.sh

# Check every image in a compose project (supports multiple -f files)
./check-arch.sh -f docker-compose.yml

# Or check images directly
./check-arch.sh node:20-alpine mongo:7 acme/legacy-tool:1.0
```

Example output:

```
acme/legacy-tool:1.0                          arm64: NO   (amd64) -> will run emulated
mongo:7                                       arm64: YES  (amd64 arm64)
node:20-alpine                                arm64: YES  (amd64 arm64)
```

The script asks the registry through `docker buildx imagetools inspect`, so it doesn't pull anything. With Compose v2 it uses `docker compose config --images`, which resolves variables and override files. Otherwise it falls back to reading `image:` lines. It exits with 1 if any image will run emulated, so you can use it in CI.

Requirements: Docker with buildx (included in Docker Desktop) and bash. On Windows, run it from WSL 2 or Git Bash.

## What else is here

- `wslconfig.example`: memory, swap and CPU caps for WSL 2. Copy it to `%UserProfile%\.wslconfig`, then run `wsl --shutdown`.
- `ARM64-Docker-Quick-Fix-Cheatsheet.pdf`: what works and what doesn't on Windows on Arm right now.

## Key facts (Windows on Arm)

- Docker Desktop for Windows on Arm is Early Access and requires WSL 2 (2.1.5+).
- The Hyper-V backend and Windows containers aren't supported on Arm.
- amd64 images run under QEMU emulation. Build your own images multi-arch:
  `docker buildx build --platform linux/amd64,linux/arm64 -t you/app:latest --push .`

## Contributing

Issues and PRs are welcome, especially reports of images or tools that misbehave on Windows on Arm.

MIT licensed.

---

A longer paid version, with a doctor script, CI templates and a guide, is at [devkits.pplx.app](https://devkits.pplx.app).
