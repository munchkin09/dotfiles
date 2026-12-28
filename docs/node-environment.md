# Entorno Node: diagnóstico y mantenimiento

La sesión examinada usa Node 24.24.0 y npm 11.21.3 desde nvm.
Homebrew mantiene otro Node, 26.15.1. Las apariciones repetidas de una misma ruta
son entradas duplicadas de PATH, no instalaciones adicionales.

| Componente | Ubicación o función |
| --- | --- |
| nvm | Selecciona la versión de Node; predeterminada `v24` |
| Node activo | `~/.nvm/versions/node/v24.24.0/bin/node` |
| npm/npx | Pertenecen al Node activo |
| Node Homebrew | `/opt/homebrew/bin/node`, accesible con `nvm use system` |
| pnpm activo | `~/.pnpm/pnpm` |
| Otro pnpm | Entrada junto a Node de nvm; comprobar si es shim de Corepack |
| Corepack | Instalado globalmente en Node 24.24.0 |

## Paquetes globales de Node 24.24.0

- `cf@1.4.0`.
- `corepack@0.37.0`.
- `npm@11.21.3`.
- `back-to-brick-deploy` enlazado al proyecto local `~/Projects/back_to_brick/deploy`.

Ese último paquete es un enlace de desarrollo: no se reproduce simplemente instalando
un paquete publicado con el mismo nombre. Cada Node de nvm tiene sus propios globales.

## Política actual

La reorganización de Zsh conserva las instalaciones y el pnpm activo. nvm se carga
explícitamente una vez; se retira su plugin de OMZ y las cargas de completaciones repetidas.
El array único de Zsh elimina rutas duplicadas conservando su primera aparición.
Las completaciones de Docker se registran antes de OMZ, evitando otro compinit.

No se elimina Node de Homebrew: el Brewfile usa entradas npm que pueden depender de ese
Node durante el aprovisionamiento. Una migración completa a nvm requeriría mover dichas
entradas a un paso explícito del instalador, después de seleccionar la versión de Node.

## Flujo diario

```zsh
node -p 'process.execPath'
nvm current
nvm use 24
# En proyectos con .nvmrc:
nvm install
nvm use
npm ls --global --depth=0
```

La carga actual no cambia automáticamente de versión al entrar en un proyecto.
Usa el gestor y lockfile definidos por cada proyecto. No alternes npm y pnpm sobre
el mismo proyecto sin decidir qué lockfile mantener.

## Antes de unificar pnpm

```zsh
pnpm --version
pnpm bin --global
pnpm list --global --depth=0
ls -l "$NVM_BIN/pnpm"
corepack pnpm --version
```

La última orden puede descargar una versión. Si los proyectos usan Corepack,
se puede planificar la retirada del pnpm independiente tras inventariar sus globales.
No se borra `~/.pnpm` durante esta limpieza.

## Verificación tras aplicar la limpieza

Abre una terminal nueva; mantén la anterior abierta mientras verificas:

```zsh
zsh -n ~/.zshrc
whence -a node npm pnpm corepack
node -p 'process.execPath'
nvm current
npm config get prefix
z dotfiles
```

El Node activo y el prefijo npm deben seguir bajo la versión elegida en `~/.nvm`.
