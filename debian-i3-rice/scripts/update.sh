#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID -ne 0 ]] || { echo "Ejecutalo sin sudo."; exit 1; }
sudo apt-get update
sudo apt-get upgrade
