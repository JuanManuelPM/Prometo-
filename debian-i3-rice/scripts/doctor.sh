#!/usr/bin/env bash
set -u
echo "Prometeo i3 Rice - diagnóstico"
echo "Sistema: $(. /etc/os-release; echo "$PRETTY_NAME")"
echo "Sesión: ${XDG_SESSION_TYPE:-desconocida} / ${DESKTOP_SESSION:-desconocida}"
echo "Perfil: $(cat "${XDG_CONFIG_HOME:-$HOME/.config}/prometeo-rice/profile" 2>/dev/null || echo no registrado)"
for bin in i3 rofi dunst picom kitty feh polybar; do
  if command -v "$bin" >/dev/null 2>&1; then printf 'OK      %s\n' "$bin"; else printf 'FALTA   %s\n' "$bin"; fi
done
if command -v i3 >/dev/null 2>&1; then i3 -C -c "${XDG_CONFIG_HOME:-$HOME/.config}/i3/config" 2>&1 || true; fi
