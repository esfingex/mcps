# Auto-arranque con systemd (quadlet)

Los **quadlets** son unidades de systemd que gestionan contenedores podman:
el contenedor arranca al iniciar sesión y muere limpiamente al cerrar, sin
scripts de middleware.

## Instalar (una vez)

```bash
mkdir -p ~/.config/containers/systemd
cp quadlet/searxng.container ~/.config/containers/systemd/
systemctl --user daemon-reload
systemctl --user start searxng.service
systemctl --user status searxng.service   # debe estar running
```

## Notas

- Con el quadlet instalado, `podman stop searxng` manual lo re-levanta al
  boot siguiente; para gestión diaria usá `systemctl --user start|stop searxng`.
- Requiere el `settings.yml` en `~/.config/searxng/` (lo crea install.sh).
- Si tu distro no monta la sesión user de systemd con lingering, activá:
  `loginctl enable-linger $USER`
