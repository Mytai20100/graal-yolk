# graal-yolk

Pterodactyl/FeatherPanel-compatible Docker images running **Oracle GraalVM Community Edition** instead of a standard OpenJDK build, for Minecraft servers (Paper, Folia, Purpur, etc.) that want the Graal JIT compiler enabled.

Built on top of the official [`ghcr.io/graalvm/jdk-community`](https://github.com/graalvm/container) images, with the same container layout (`container` user, `/home/container` home directory, `STARTUP` variable parsing) used by [pterodactyl/yolks](https://github.com/pterodactyl/yolks), so it's a drop-in replacement for any Java-based egg.

## Available tags

| Tag | Java Version | Notes |
|-----|--------------|-------|
| `17` | GraalVM JDK 17 (LTS) | For older server jars still requiring Java 17 |
| `21` | GraalVM JDK 21 (LTS) | Recommended default — widest plugin/mod compatibility |
| `25` | GraalVM JDK 25 (Latest) | For Minecraft 26.1+ which requires Java 25 |

## Pull

```bash
docker pull ghcr.io/mytai20100/graal-yolk:21
```

## Usage in Pterodactyl / FeatherPanel

Add the image URL under your egg's **Docker Images**, for example:

```json
"docker_images": {
    "GraalVM 21 LTS": "ghcr.io/mytai20100/graal-yolk:21",
    "GraalVM 25": "ghcr.io/mytai20100/graal-yolk:25",
    "GraalVM 17 LTS": "ghcr.io/mytai20100/graal-yolk:17"
}
```

To actually enable the Graal JIT compiler at runtime (it is not on by default), add these flags to your egg's **Startup Command**:

```
java -Xms128M -XX:MaxRAMPercentage=95.0 -XX:+UnlockExperimentalVMOptions -XX:+EnableJVMCI -XX:+UseJVMCICompiler -XX:+UseG1GC -jar {{SERVER_JARFILE}}
```

## What's inside

- Oracle GraalVM Community JDK (from the official GraalVM container image)
- Common server dependencies: `curl`, `lsof`, `git`, `tar`, `sqlite`, `fontconfig`, `tzdata`, `iproute`, `freetype`, `zip`/`unzip`
- `tini` (static binary — not available in the Oracle Linux base repos, so it's downloaded directly from [krallin/tini](https://github.com/krallin/tini) releases)
- A `container` user with home `/home/container`, as required by Pterodactyl/FeatherPanel
- The standard yolks-style `entrypoint.sh` that parses the `STARTUP` environment variable and execs the final command

## Building locally

```bash
docker build --build-arg JAVA_VERSION=21 -t ghcr.io/mytai20100/graal-yolk:21 .
docker build --build-arg JAVA_VERSION=25 -t ghcr.io/mytai20100/graal-yolk:25 .
docker build --build-arg JAVA_VERSION=17 -t ghcr.io/mytai20100/graal-yolk:17 .
```

## Pushing to GitHub Container Registry

```bash
echo "$GITHUB_TOKEN" | docker login ghcr.io -u mytai20100 --password-stdin
docker push ghcr.io/mytai20100/graal-yolk:21
docker push ghcr.io/mytai20100/graal-yolk:25
docker push ghcr.io/mytai20100/graal-yolk:17
```

After the first push, the package is private by default. Make it public under:
`https://github.com/users/mytai20100/packages/container/graal-yolk/settings` → **Danger Zone** → **Change visibility**.

## Caveats

- Base images are **Oracle Linux 9** (Java 17/21) and **Oracle Linux 10** (Java 25) — package names differ from Debian/Ubuntu-based images, so `microdnf` is used instead of `apt`.
- The Graal JIT compiler is more aggressive than the default C2 compiler. Some plugins/mods that rely heavily on reflection or bytecode manipulation (older ProtocolLib builds, some ASM-based libraries) have occasionally reported issues under Graal JIT. Test in a staging environment before using in production.
- Not affiliated with or endorsed by Oracle or the GraalVM project — this is an independent build combining the official GraalVM container images with the Pterodactyl/FeatherPanel container conventions.