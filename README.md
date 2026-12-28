# Dotfiles de macOS

Configuración de Kitty, Zsh y Git, y selección de aplicaciones en `Brewfile`.
Compatible con Bash 3.2 de macOS. El instalador localiza el repositorio automáticamente.

## Instalación

```sh
git clone https://github.com/munchkin09/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
./install.sh --dry-run
./install.sh
./install.sh --check
```

Homebrew puede solicitar permisos e instalar las herramientas de línea de comandos de Xcode.
El instalador descarga el instalador oficial de Homebrew si falta. Instala las dependencias
con `brew bundle install --no-upgrade`: no solicita una actualización general ni desinstala paquetes.
El Brewfile sigue las versiones disponibles; no es un archivo de versiones bloqueadas.
Oh My Zsh y Powerlevel10k se clonan si faltan; las instalaciones existentes no se actualizan.
Los paquetes npm necesitan acceso al registro correspondiente, especialmente si son privados.
Docker Desktop, credenciales, runtimes de nvm y herramientas experimentales no se aprovisionan.

| Comando | Acción |
| --- | --- |
| `./install.sh --dry-run` | Muestra las operaciones sin aplicarlas |
| `./install.sh --brew-only` | Homebrew y Brewfile |
| `./install.sh --shell-only` | Oh My Zsh, Powerlevel10k y directorio nvm |
| `./install.sh --links-only` | Enlaces y hook local de Git |
| `./install.sh --check` | Comprueba enlaces y dependencias sin instalarlos |

`--dry-run` puede combinarse con los modos de instalación. `--check` consulta Homebrew;
no instala paquetes. Los modos de aprovisionamiento requieren macOS, pero las pruebas de enlaces
pueden ejecutarse en Linux. No se cambian preferencias de macOS ni el shell predeterminado.

## Enlaces y recuperación

Se enlazan `.zshrc`, `.gitconfig` y `kitty` a sus ubicaciones en HOME.
Se respetan enlaces equivalentes, incluso relativos. Los destinos existentes, incluidos enlaces
rotos, se trasladan a un directorio único `~/.dotfiles-backup/install.XXXXXXXX`, conservando su ruta.
Los enlaces de directorios padre, como `~/.config`, se respetan: revisa el dry-run si los utilizas.
Para restaurar un archivo, elimina únicamente el enlace creado y devuelve el archivo del backup
al destino indicado. Las instalaciones de paquetes no se revierten automáticamente.

El hook de Gitleaks se activa sólo en este clon y no reemplaza un `core.hooksPath` personalizado.
Necesita `gitleaks` disponible: si falta, bloquea el commit con instrucciones de instalación.

## Zsh y configuración privada

Powerlevel10k se carga una sola vez desde Oh My Zsh. El archivo histórico
`powerlevel10k.zsh-theme` no es una configuración del prompt ni una distribución completa;
se conserva como referencia, pero no se enlaza.
Tu apariencia personal se guarda en `~/.p10k.zsh`: si ya lo tienes, se conserva.
Para reproducirla, revisa y copia ese archivo a la raíz del repositorio; el instalador lo enlazará.
Si falta, ejecuta `p10k configure` en una terminal nueva.

Las opciones locales pueden ir en `~/.zshrc.local`. Las credenciales van fuera del repositorio,
por ejemplo en `~/.secrets.zsh`, con permisos `chmod 600 ~/.secrets.zsh`.
Ambos se cargan al final de Zsh. No guardes tokens en los archivos versionados.

## Mantenimiento y validación

```sh
brew bundle check --file=Brewfile
bash tests/install.sh
shellcheck install.sh tests/install.sh .githooks/pre-commit
zsh -n .zshrc
gitleaks dir --redact .
gitleaks git --redact .
```

Revisa `git diff` antes de cada commit. Mantén el Brewfile como selección deliberada:
`brew bundle dump --force` sobrescribiría esa selección con todo lo instalado.
Los tests usan un HOME temporal y comprueban backup, enlaces rotos, rutas con espacios,
idempotencia y ausencia de cambios durante dry-run. CI comprueba también sintaxis y secretos
presentes en los archivos; el comando `gitleaks git` anterior revisa el historial por separado.
