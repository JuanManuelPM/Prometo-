#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="balanced"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$CONFIG_DIR/prometeo-backups/$(date +%Y%m%d-%H%M%S)"
STATE_DIR="$CONFIG_DIR/prometeo-rice"

log(){ printf '\n[Prometeo i3] %s\n' "$*"; }
die(){ printf '\nERROR: %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Ejecutalo como usuario normal, no con sudo."
[[ -r /etc/os-release ]] || die "No se pudo identificar la distribución."
. /etc/os-release
[[ "${ID:-}" == debian && "${VERSION_ID:-}" == 13 ]] || die "Este instalador está preparado para Debian 13 (Trixie). Detectado: ${PRETTY_NAME:-desconocido}"
command -v apt-get >/dev/null || die "No se encontró APT."
command -v sudo >/dev/null || die "Instalá sudo y agregá tu usuario al grupo sudo."

if ! ping -c1 -W3 deb.debian.org >/dev/null 2>&1; then
  log "No se pudo verificar conexión con deb.debian.org. Revisá Internet/DNS."
  read -r -p "¿Continuar de todos modos? [s/N] " answer
  [[ "$answer" =~ ^[sS]$ ]] || exit 1
fi

if grep -qi 'battery' /sys/class/power_supply/*/type 2>/dev/null; then DEVICE="laptop"; else DEVICE="desktop"; fi
log "Debian: $PRETTY_NAME | Arquitectura: $(dpkg --print-architecture) | Perfil de hardware: $DEVICE"

printf '\nElegí el perfil:\n  1) balanced (recomendado)\n  2) minimal\n  3) custom\n'
read -r -p "Opción [1]: " choice
case "${choice:-1}" in 1) PROFILE=balanced;; 2) PROFILE=minimal;; 3) PROFILE=custom;; *) die "Opción inválida.";; esac

BASE=(i3-wm i3status i3lock rofi dunst picom feh kitty x11-xserver-utils x11-xinit)
BALANCED=(polybar network-manager-gnome pavucontrol flameshot brightnessctl playerctl copyq fonts-jetbrains-mono xss-lock)
OPTIONAL=()
if [[ "$PROFILE" == balanced ]]; then
  OPTIONAL=("${BALANCED[@]}")
elif [[ "$PROFILE" == custom ]]; then
  for pkg in "${BALANCED[@]}"; do
    read -r -p "¿Instalar $pkg? [S/n] " answer
    [[ "${answer:-s}" =~ ^[sS]$ ]] && OPTIONAL+=("$pkg")
  done
fi

AVAILABLE=()
MISSING=()
for pkg in "${BASE[@]}" "${OPTIONAL[@]}"; do
  if apt-cache show "$pkg" >/dev/null 2>&1; then AVAILABLE+=("$pkg"); else MISSING+=("$pkg"); fi
done
log "Se instalarán: ${AVAILABLE[*]}"
(("${#MISSING[@]}"==0)) || log "Paquetes no disponibles en tus repositorios y omitidos: ${MISSING[*]}"
read -r -p "Continuar con APT y configurar i3? [s/N] " confirm
[[ "$confirm" =~ ^[sS]$ ]] || { log "Cancelado sin cambios."; exit 0; }

mkdir -p "$BACKUP_DIR" "$CONFIG_DIR/i3" "$STATE_DIR"
for path in "$CONFIG_DIR/i3/config" "$CONFIG_DIR/polybar" "$CONFIG_DIR/rofi" "$CONFIG_DIR/dunst"; do
  if [[ -e "$path" ]]; then
    dest="$BACKUP_DIR${path#"$CONFIG_DIR"}"
    mkdir -p "$(dirname "$dest")"
    cp -a "$path" "$dest"
  fi
done

sudo apt-get update
sudo apt-get install -y --no-install-recommends "${AVAILABLE[@]}"

if [[ ! -e "$CONFIG_DIR/i3/config" ]]; then
  install -m 0644 "$ROOT/config/i3/config" "$CONFIG_DIR/i3/config"
else
  log "Ya existe ~/.config/i3/config; se conserva y el ejemplo queda en $ROOT/config/i3/config"
fi
printf '%s\n' "$PROFILE" > "$STATE_DIR/profile"
printf '%s\n' "$DEVICE" > "$STATE_DIR/device"
printf '%s\n' "$ROOT" > "$STATE_DIR/source"
log "Instalación terminada. Backup: $BACKUP_DIR"
log "Cerrá sesión y elegí la sesión i3 en tu gestor de inicio."
