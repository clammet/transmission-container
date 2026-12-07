# transmission-container

A Linux ARM64 image of the [Transmission](https://github.com/transmission/transmission) daemon, web interface, and command-line tools, built from the official release source.

## Run Transmission

```sh
docker run -d --name transmission \
  -p 127.0.0.1:9091:9091 \
  -p 51413:51413/tcp -p 51413:51413/udp \
  -v transmission-config:/config \
  -v transmission-downloads:/downloads \
  ghcr.io/clammet/transmission-container:latest \
  --download-dir /downloads --allowed '*'
```

Open <http://localhost:9091/transmission/web/>. The example publishes the web UI on the host loopback address. Set a narrower RPC allowlist and enable Transmission RPC authentication before exposing the UI to other machines. For bind mounts, make the config and download directories writable by UID and GID `1000`.

GHCR initially creates packages with private visibility. Authenticate Docker to GHCR for private pulls. A package administrator can enable anonymous pulls in the [package settings](https://docs.github.com/en/packages/learn-github-packages/configuring-a-packages-access-control-and-visibility).

## Automatic builds

The [build workflow](.github/workflows/build.yml) checks the [latest stable upstream release](https://github.com/transmission/transmission/releases/latest) hourly. When a release needs publishing, it verifies the official source archive's SHA-256, builds and smoke-tests the image on a native ARM64 runner, and pushes both `latest` and the upstream version tag, such as `4.1.4`. Pushes to the build files on `main` also rebuild the image. Run **Build Transmission image** from the Actions tab to check on demand or force a rebuild.

GitHub can pause scheduled workflows after 60 days of repository inactivity. If that happens, [re-enable the workflow](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/disable-and-enable-workflows) from the Actions tab.
