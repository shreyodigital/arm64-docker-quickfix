<a href="https://devkits.pplx.app"><img src=".github/assets/devkits-banner.png" alt="DevKits: production-ready Node, Angular, MongoDB and Docker kits" width="100%"></a>

# Docker on Windows ARM64: Quick Fix

A free cheat sheet and helper script for running Docker on Windows on Arm laptops (Snapdragon X, Surface Pro, etc.).

- `ARM64-Docker-Quick-Fix-Cheatsheet.pdf`: 2-page cheat sheet
- `check-arch.sh`: shows which of your images are amd64 (and therefore running emulated and slow)
- `wslconfig.example`: sane WSL 2 memory/swap limits

## Key facts
- Docker Desktop for Windows on Arm is Early Access and requires WSL 2 (2.1.5+)
- Hyper-V backend and Windows containers aren't supported on Arm
- amd64 images run under QEMU emulation; build multi-arch with `docker buildx build --platform linux/amd64,linux/arm64`

## Want the full kit?
The **Docker on Windows ARM64 Survival Kit** adds a doctor PowerShell script, a native engine-in-WSL setup, multi-arch Dockerfile and compose templates, a CI workflow and a 10-page guide: **[devkits.pplx.app](https://devkits.pplx.app)**

MIT licensed.
