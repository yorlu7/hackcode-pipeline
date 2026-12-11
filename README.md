# Taller "Hackea tu propio código" — Pipeline de seguridad

Repositorio de trabajo del taller de Desarrollo Seguro. Contiene la plantilla del
pipeline de seguridad que vas a completar y ejecutar en tu computadora con
[act](https://nektosact.com), sin subir nada a GitHub.

## Qué hay aquí

| Archivo | Para qué sirve |
| --- | --- |
| `.github/workflows/seguridad.yml` | Plantilla del pipeline: tres jobs (secretos, SAST y SCA) con líneas `TODO` para completar |
| `.actrc` | Configuración de act: usa las imágenes ya cargadas y no descarga nada |
| `preparar.sh` | Copia el pipeline y las reglas de Semgrep dentro de la app que vas a escanear |
| `verificar.sh` | Comprueba que tu computadora tiene todo lo necesario |

## Antes de empezar

Todo se ejecuta en la **terminal de Ubuntu (WSL)**. La estructura de carpetas es:

```text
~/taller/
├── taller-devsecops/   # este repositorio
├── semgrep-rules/      # reglas de Semgrep (las prepara el instructor)
├── juice-shop/         # app para los Labs 1 y 2
└── VAmPI/              # app para el Lab 3
```

```bash
mkdir -p ~/taller && cd ~/taller
git clone https://github.com/<organizacion>/taller-devsecops.git
git clone --depth 1 --branch v20.5.0 https://github.com/juice-shop/juice-shop.git
git clone https://github.com/erev0s/VAmPI.git
cd VAmPI && git checkout 9d79f9dc3cdab2ed27028d52586bf2368cff3aa6 && git switch -c remediacion && cd ..

cd taller-devsecops && ./verificar.sh
```

La verificación debe terminar con **0 fallas**. Si no, avisa al instructor.

## Lab 1 — Escaneo manual de Juice Shop

```bash
cd ~/taller/juice-shop

# Secretos
docker run --rm -v "$PWD":/repo zricethezav/gitleaks:v8.30.1 dir /repo --redact -v

# Análisis estático
semgrep scan --metrics=off --severity ERROR \
  --config ~/taller/semgrep-rules/javascript \
  --config ~/taller/semgrep-rules/typescript routes

# Dependencias
trivy fs --scanners vuln --severity HIGH,CRITICAL .
```

## Lab 2 — Pipeline con act sobre Juice Shop

```bash
~/taller/taller-devsecops/preparar.sh ~/taller/juice-shop javascript typescript
cd ~/taller/juice-shop
act -l                 # lista los jobs: secretos, sast, sca
```

Completa los `TODO` de `.github/workflows/seguridad.yml` y ejecuta un job a la vez:

```bash
act -j secretos
act -j sast
act -j sca
```

Pistas:

- El campo `args` lleva el mismo comando que usaste en el Lab 1.
- Para que un job falle cuando hay hallazgos: `--error` en Semgrep y `--exit-code 1` en Trivy.
- Excluye la carpeta de reglas del análisis: `--exclude reglas` en Semgrep y `--skip-dirs reglas` en Trivy.

## Lab 3 — Desafío de remediación con VAmPI

```bash
~/taller/taller-devsecops/preparar.sh ~/taller/VAmPI python
cd ~/taller/VAmPI
act -j sast
act -j sca
act -j secretos
```

Adapta el workflow a Python, encuentra lo que el pipeline no detecta, corrige el
código en tu rama `remediacion` y vuelve a ejecutar el pipeline hasta que pase.

## Reglas del taller

- Ataca solo VAmPI en tu propia computadora (`localhost`).
- No subas secretos, ni siquiera de prueba, a ningún repositorio.
- Tus ramas y commits son locales: si quieres conservar tu trabajo, haz un fork de VAmPI en tu cuenta de GitHub.
