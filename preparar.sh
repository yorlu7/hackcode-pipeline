#!/usr/bin/env bash
# Copia el pipeline y las reglas de Semgrep dentro de una app del taller.
#
# Uso:
#   ./preparar.sh ~/workshop-hackcode/juice-shop javascript typescript   # Lab 2
#   ./preparar.sh ~/workshop-hackcode/VAmPI python                       # Lab 3
#
# Solo copia los archivos .yaml de las reglas (no sus archivos de prueba),
# para que Semgrep, Trivy y Gitleaks no analicen el codigo de ejemplo de las reglas.
# By Jorge Jara (@JorLu.JarLin)

set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Uso: $0 <carpeta-de-la-app> <lenguaje> [lenguaje...]" >&2
  exit 1
fi

DESTINO="$(cd "$1" && pwd)"; shift
BASE="$(cd "$(dirname "$0")" && pwd)"
REGLAS="${SEMGREP_RULES:-$HOME/workshop-hackcode/semgrep-rules}"

[ -d "$REGLAS" ] || { echo "No encuentro las reglas en $REGLAS (git clone --depth 1 https://github.com/semgrep/semgrep-rules.git)" >&2; exit 1; }

cp -r "$BASE/.github" "$BASE/.actrc" "$DESTINO/"
mkdir -p "$DESTINO/reglas"
for lenguaje in "$@"; do
  [ -d "$REGLAS/$lenguaje" ] || { echo "No existe la carpeta de reglas: $REGLAS/$lenguaje" >&2; exit 1; }
  (cd "$REGLAS" && find "$lenguaje" -name '*.yaml' ! -name '*.test.yaml' -exec cp --parents {} "$DESTINO/reglas/" \;)
done

echo "Listo: pipeline y $(find "$DESTINO/reglas" -name '*.yaml' | wc -l) reglas copiadas en $DESTINO"
echo "Siguiente paso: cd $DESTINO && act -l"
