# 🤖 xr_teleoperate — Docker Setup

> Containerized environment for the [Unitree xr_teleoperate](https://github.com/unitreerobotics/xr_teleoperate) project — teleoperation of Unitree humanoid robots using XR devices (Apple Vision Pro, PICO 4 Ultra, Meta Quest 3).

---

## 📁 Project Structure

```
xr_teleoperate_docker/
├── Dockerfile
├── docker-compose.yml
└── certs/                  # Optional: custom SSL certs (Apple Vision Pro only)
    ├── cert.pem
    └── key.pem
```

---

## 🧰 Prerequisites

- [Docker Desktop](https://docs.docker.com/get-docker/) (Mac/Windows) or Docker Engine (Linux)
- Docker Compose v2+

Verify your installation:
```bash
docker --version
docker compose version
```

---

## 🏗️ Build

### Linux / Intel Mac
```bash
docker compose build
```

### Apple Silicon Mac (M1/M2/M3/M4)
Since the target machine is Linux x86_64, you must cross-compile:
```bash
docker buildx build --platform linux/amd64 -t xr_teleoperate:latest .
```
> ⚠️ Cross-compilation via emulation is slower than a native build. Expect a longer build time.

---

## 🚀 Run

### Default (simulation, headless)
```bash
docker compose up
```

### Interactive mode (keyboard controls: `r` / `s` / `q`)
```bash
docker compose run --rm xr_teleoperate
```

### Custom arguments
```bash
docker compose run --rm xr_teleoperate --sim --arm=G1_29 --ee=dex3 --record
```

### Physical robot (no simulation)
```bash
docker compose run --rm xr_teleoperate --arm=G1_29 --ee=dex3
```

---

## ⚙️ Configuration

You can change the default launch arguments by editing the `command` field in `docker-compose.yml`:

```yaml
command: ["--sim", "--headless", "--arm=G1_29", "--ee=dex3"]
```

| Argument | Description | Options | Default |
|---|---|---|---|
| `--arm` | Robot arm type | `G1_29` `G1_23` `H1_2` `H1` | `G1_29` |
| `--ee` | End-effector type | `dex1` `dex3` `inspire_ftp` `inspire_dfx` `brainco` | None |
| `--sim` | Enable simulation mode | — | off |
| `--headless` | Run without display | — | off |
| `--record` | Enable data recording | — | off |
| `--input-mode` | XR input mode | `hand` `controller` | `hand` |

---

## 🔒 SSL Certificates

A self-signed certificate is automatically generated during the build for **Pico / Quest** devices.

For **Apple Vision Pro**, you need a custom certificate with your host IP in the Subject Alternative Name:

```bash
mkdir certs
openssl genrsa -out certs/rootCA.key 2048
openssl req -x509 -new -nodes -key certs/rootCA.key -sha256 -days 365 \
    -out certs/rootCA.pem -subj "/CN=xr-teleoperate"
openssl genrsa -out certs/key.pem 2048
openssl req -new -key certs/key.pem -out certs/server.csr -subj "/CN=localhost"

# Replace 192.168.x.x with your actual host IP
cat > certs/server_ext.cnf <<EOF
subjectAltName = @alt_names
[alt_names]
DNS.1 = localhost
IP.1 = 192.168.x.x
EOF

openssl x509 -req -in certs/server.csr -CA certs/rootCA.pem -CAkey certs/rootCA.key \
    -CAcreateserial -out certs/cert.pem -days 365 -sha256 -extfile certs/server_ext.cnf
```

Then uncomment the certs volume in `docker-compose.yml`:
```yaml
volumes:
  - ./certs:/root/.config/xr_teleoperate/
```

---

## 🖥️ GUI / Display (Linux hosts only)

If you want to run with a display (non-headless), allow Docker to access your X11 server first:
```bash
xhost +local:docker
```
Make sure the `DISPLAY` environment variable and the X11 socket volume are set in `docker-compose.yml` (they are by default).

---

## 📦 Transfer Image to Another Machine

**Save:**
```bash
docker save xr_teleoperate:latest | gzip > xr_teleoperate.tar.gz
```

**Transfer:**
```bash
scp xr_teleoperate.tar.gz user@<target-ip>:~/xr_teleoperate_docker/
```

**Load & run on target:**
```bash
docker load < xr_teleoperate.tar.gz
docker compose up
```

---

## 🐛 Debugging

View logs:
```bash
docker compose logs
```

Open a shell inside the container:
```bash
docker compose run --rm --entrypoint bash xr_teleoperate
```

Build with full output:
```bash
docker compose build --progress=plain
```

---

## 🌐 Connecting Your XR Headset

Once the container is running:

1. Connect your XR headset to the same Wi-Fi as your host machine
2. Open the browser on your headset and navigate to:
   ```
   https://<your-host-ip>:8012/?ws=wss://<your-host-ip>:8012
   ```
3. Accept the SSL certificate warning
4. Click **Virtual Reality** in the Vuer UI
5. Press `r` in the terminal to begin teleoperation

---

## ⌨️ Keyboard Controls

| Key | Action |
|---|---|
| `r` | Start teleoperation |
| `s` | Start / stop recording |
| `q` | Quit |

---

## 📝 Notes

- `network_mode: host` is required for CycloneDDS robot communication and is only supported on **Linux hosts**. On Mac/Windows you will need manual port mapping instead.
- Recorded data is saved to `./data` on your host machine (mapped via Docker volume).
- This Docker setup is based on the original [xr_teleoperate](https://github.com/unitreerobotics/xr_teleoperate) repository by Unitree Robotics.

---

## 📄 License

This project follows the license of the upstream [xr_teleoperate](https://github.com/unitreerobotics/xr_teleoperate/blob/main/LICENSE) repository.
