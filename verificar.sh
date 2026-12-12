#!/usr/bin/env bash
# Verificación del entorno - Taller "Hackea tu propio código"
# Ejecutar en la terminal de Ubuntu (WSL), desde la carpeta del repositorio
# Jorge Jara (@JorLu.JarLin)

ok=0; fallas=0
chequeo() {  # $1 = descripción, resto = comando
  local desc="$1"; shift
  if "$@" > /dev/null 2>&1; then echo "[OK]    $desc"; ok=$((ok+1))
  else echo "[FALLA] $desc"; fallas=$((fallas+1)); fi
}

chequeo "Git instalado"               git --version
chequeo "Docker accesible desde WSL"  docker info
chequeo "act instalado"               act --version
chequeo "Semgrep instalado"           semgrep --version
chequeo "Trivy instalado"             trivy --version
chequeo "Reglas de Semgrep clonadas"  test -d "$HOME/workshop-hackcode/semgrep-rules/python"

for img in catthehacker/ubuntu:act-latest semgrep/semgrep:1.189.0 \
           zricethezav/gitleaks:v8.30.1 aquasec/trivy:0.77.0 \
           erev0s/vampi:latest; do
  chequeo "Imagen $img"               docker image inspect "$img"
done

chequeo "Workflow visible para act"   act -l

echo "----------------------------------------"
echo "Correctos: $ok   Fallas: $fallas"
[ "$fallas" -eq 0 ] && echo "Equipo LISTO para el taller: H@ckC0d3!" || echo "Revisar las fallas antes del taller"
