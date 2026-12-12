# DaniOS

DaniOS 1.1.3 «Aurora» (base 1.0 «Café») — Distribución Linux basada en Debian 13
con **KDE Plasma por defecto** y 4 escritorios a elegir (GNOME, XFCE y Cinnamon),
más el asistente de voz **Dani** offline y el gestor de paquetes **`dani`**.

Una sola ISO para AMD, Intel y NVIDIA. Se puede instalar y usar **sin internet**
con KDE Plasma: el escritorio y todas sus apps vienen dentro de la ISO.

Descarga: https://github.com/danielmorenovillegas2026-collab/DaniOS/releases/tag/v1.1.3

Web: https://danielmorenovillegas2026-collab.github.io/DaniOS/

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
dani buscar navegador
```

## Enlaces

- Web: https://danielmorenovillegas2026-collab.github.io/DaniOS/
- GitHub: https://github.com/danielmorenovillegas2026-collab/DaniOS
- Espejo de descarga: https://downloads.sourceforge.net/project/danios-linux/DaniOS-linux-1.1.3.iso
