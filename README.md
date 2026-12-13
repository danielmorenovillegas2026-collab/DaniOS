# DaniOS

DaniOS 1.2 «Polaris» (base 1.0 «Café») — Distribución Linux basada en Debian 13
con **KDE Plasma por defecto** y 4 escritorios a elegir (GNOME, XFCE y Cinnamon),
más el asistente de voz **Dani** offline y el gestor de paquetes **`dani`**.

Una sola ISO para AMD, Intel y NVIDIA. Se puede instalar y usar **sin internet**
con KDE Plasma: el escritorio y todas sus apps vienen dentro de la ISO.

Descarga: https://github.com/danielmorenovillegas2026-collab/DaniOS/releases/tag/v1.2

Web: https://danielmorenovillegas2026-collab.github.io/DaniOS/

## Lo nuevo en 1.2 «Polaris»

- **Seguridad por defecto**: al instalar ya no hay autologin ni `sudo` sin
  contraseña. En Live se mantiene la comodidad.
- **Actualizaciones sin reinstalar la ISO**: repositorio APT propio y firmado
  (`sudo dani repo`, después `sudo dani upgrade`).
- **Ajustes rápidos con botones**: modo gaming, driver NVIDIA, Flatpak,
  repositorio e inicio rápido, sin abrir una terminal.
- **`sudo dani nvidia`** y **`sudo dani flatpak`**: un comando para cada cosa.
- **`dani voz`**: lista, cambia y descarga voces neuronales de Piper.
- **`danios-seguridad`**: consulta y cambia el estado de la cuenta.
- **Arranque «Polaris»**: pantalla de carga y menú de arranque nuevos, con
  acento blanco hielo (`#dceeff`) y cian (`#5eead4`) sobre la base Aurora.

Se conserva todo lo de la 1.1.3: fastfetch con el pingüino, `dani gaming`, modos
de voz, sonidos propios, Centro de bienvenida, Ajustes rápidos, Apariencia y el
arreglo de arranque `/EFI/debian/grub.cfg`.

## Lo nuevo en 1.1.3 «Aurora»

- Pantalla de arranque con el pingüino, el mensaje «Preparando DaniOS 1.1.3
  «Aurora»» y barra de progreso.
- **fastfetch** con el pingüino de DaniOS al abrir la terminal (una vez por sesión).
- **`sudo dani gaming`**: Steam, Lutris, GameMode, MangoHud, Vulkan y Mesa de 32/64 bits.
- **Modos de voz** en Dani: «modo estudio», «modo noche», «modo día», «modo juego»
  y «modo no molestar».
- Las notas de «Dani, anota…» se guardan en `~/DaniOS/files/notas.txt`.
- Tema de **sonidos propio** (inicio de sesión, avisos y errores).
- Tres apps nuevas: **Centro de bienvenida**, **Ajustes rápidos** y **Apariencia de DaniOS**.
- Instalador arreglado: crea `/EFI/debian/grub.cfg` para que el GRUB firmado de
  Debian encuentre su configuración y el sistema instalado arranque siempre.

## Gestor de paquetes

```sh
sudo dani update
sudo dani upgrade
sudo dani install vlc
sudo dani gaming
sudo dani nvidia            # driver propietario
sudo dani flatpak           # Flatpak + Flathub
sudo dani seguridad         # estado de seguridad de la cuenta
sudo dani repo              # añade el repositorio oficial
dani voz                    # lista / cambia la voz del asistente
sudo dani voz instalar es_ES-davefx-medium
dani buscar navegador
```

## Actualizar sin reinstalar la ISO

DaniOS publica sus aplicaciones en un repositorio `.deb` propio y firmado:

```sh
# una sola vez
sudo dani repo
# a partir de ahí
sudo dani update && sudo dani upgrade
```

- Índice: https://danielmorenovillegas2026-collab.github.io/DaniOS/repo/
- Clave de firma: `7373 A33E 5AC3 4E92`
- Paquete de configuración: `repo/danios-repo_1.0_all.deb`

El paquete `danios-apps` (versión `1.2`) incluye además:

- **Seguridad por defecto** en equipos instalados: sin autologin y con `sudo`
  pidiendo contraseña. El modo Live no se toca.
- **Ajustes rápidos** con botones para modo gaming, driver NVIDIA, Flatpak y
  el inicio rápido sin contraseña (opcional y reversible).
- **`dani voz`** para listar, cambiar y descargar voces neuronales de Piper en
  español (la 1.1.3 ya trae `es_MX-ald-medium` y funciona sin internet).


## Identidad visual

- **Aurora** es la paleta base: noche profunda con degradados rosa (`#ec4899`) y morado (`#8b5cf6`).
- **Polaris** es el acento de la serie 1.2: blanco hielo (`#dceeff`) y cian estrella (`#5eead4`).
  Vive en los detalles (subrayado de títulos, sello de versión, bordes, hovers), no en un recoloreado completo.
- Regla práctica: si algo es «Aurora» se queda como está; lo nuevo de la 1.2 usa Polaris.

## Enlaces

- Web: https://danielmorenovillegas2026-collab.github.io/DaniOS/
- GitHub: https://github.com/danielmorenovillegas2026-collab/DaniOS
- Espejo de descarga: https://downloads.sourceforge.net/project/danios-linux/DaniOS-linux-1.1.3.iso
