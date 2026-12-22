# Prometeo i3 Rice

Instalador modular para Debian 13 (Trixie), basado en i3wm y paquetes oficiales de Debian. Regolith se toma como referencia de integración; no se instala encima del sistema.

## Instalación

Después de instalar Debian con un usuario normal y conexión a Internet:

```bash
git clone --depth 1 https://github.com/JuanManuelPM/Prometo-.git
cd Prometo-/debian-i3-rice
chmod +x install.sh
./install.sh
```

El instalador pide la contraseña de sudo cuando APT la necesita. No modifica particiones, cifrado, usuarios, contraseñas, GRUB ni el display manager.

## Perfiles

- **balanced** (predeterminado): i3, Polybar, Rofi, Dunst, Picom, Kitty y utilidades de escritorio.
- **minimal**: i3, Rofi, Dunst, terminal y utilidades esenciales.
- **custom**: permite elegir paquetes opcionales individualmente.

## Qué hace

1. Comprueba Debian 13, conexión y permisos.
2. Detecta portátil/desktop y arquitectura.
3. Hace backup de las configuraciones existentes en `~/.config/prometeo-backups/`.
4. Instala paquetes disponibles desde los repositorios configurados de Debian.
5. Copia una configuración inicial de i3 sin pisar archivos preexistentes.
6. Guarda el perfil elegido en `~/.config/prometeo-rice/profile`.

No agrega repositorios externos ni instala Regolith, GNOME, KDE, drivers propietarios o software descargado de terceros.

## Después de instalar

Cerrá sesión y elegí **i3** en el selector de sesiones. Para revisar el sistema:

```bash
bash ./scripts/doctor.sh
```

Para actualizar los paquetes del rice:

```bash
bash ./scripts/update.sh
```

## Personalización

Editá los archivos de `config/` y volvé a ejecutar el instalador. Los archivos existentes se respaldan antes de reemplazarse. La configuración activa de i3 está en `~/.config/i3/config`.

## Seguridad y límites

- No ejecutar como root: el instalador usa sudo solo para APT.
- No ejecuta `curl | bash`.
- No guarda credenciales ni secretos.
- No cambia particiones ni cifrado.
- No fuerza un gestor de inicio de sesión.
- Está preparado para Debian 13; no se presenta como probado en hardware que no fue ejecutado.
