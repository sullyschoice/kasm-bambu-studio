# Kasm Bambu Studio
Bambu Studio (https://github.com/bambulab/BambuStudio) is Bambu Lab's slicer for 3D printing. Packaged for Kasm Workspaces (https://kasmweb.com)

Load this image into Kasm Workspaces by adding the Sully's Choice Kasm Workspace Registry: https://sullyschoice.github.io/kasm-registry/

Every build installs the latest stable release from the official Ubuntu 24.04 AppImage, extracted to `/opt/bambu-studio`.

Google Chrome is included as the default browser, so signing in to a Bambu Lab account works from inside the workspace.

A GPU is optional. Without one the 3D view uses software rendering, which is slower with large models.

## Tags
- `latest`, `1.19.0-rolling` - Kasm Workspaces 1.19 and older
- `1.20.0-rolling` - Kasm Workspaces 1.20 and newer

## Manual Run

```bash
sudo docker run --rm -it --shm-size=512m -p 6901:6901 -e VNC_PW=password sccr.sullyschoice.net/sullyschoice/kasm-bambu-studio:latest
```

Access via your browser: `https://<your ip>:6901` username: `kasm_user` , password: `password`

## Build
```bash
sudo docker build -t bambu-studio:latest -f Dockerfile .
# Kasm 1.20 variant
sudo docker build --build-arg BASE_TAG=develop -t bambu-studio:1.20.0-rolling -f Dockerfile .
# Pin a Bambu Studio release instead of the latest
sudo docker build --build-arg BAMBU_VERSION=v02.09.02.65 -t bambu-studio:latest -f Dockerfile .
```
