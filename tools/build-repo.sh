#!/bin/bash
# ------------------------------------------------------------
#  build-repo.sh — construye el repositorio .deb de DaniOS
#
#  Genera:
#    docs/repo/                       repositorio apt listo para GitHub Pages
#      pool/main/d/danios-apps_*.deb
#      dists/stable/main/binary-amd64/{Packages,Packages.gz}
#      dists/stable/{Release,InRelease,Release.gpg}
#      danios-archive-keyring.asc     clave pública
#      danios-repo_*_all.deb          instala clave + sources.list
#
#  Uso:  ./tools/build-repo.sh [VERSION]
# ------------------------------------------------------------
set -euo pipefail

VERSION="${1:-1.1.3+2}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ROOTFS="/home/danielmv/iso-work/rebuild/rootfs"
REPO="$ROOT/docs/repo"
KEYDIR="/home/danielmv/iso-work/keys"
KEYID_FILE="$KEYDIR/danios-archive.keyid"
GNUPGHOME_DIR="$KEYDIR/gnupg"
CODENAME="stable"
COMPONENT="main"
ARCH="amd64"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

[ -d "$ROOTFS" ] || { echo "No existe el rootfs: $ROOTFS" >&2; exit 1; }

# --- 1. clave GPG del repositorio ---------------------------------
mkdir -p "$KEYDIR" "$GNUPGHOME_DIR"
chmod 700 "$GNUPGHOME_DIR"
export GNUPGHOME="$GNUPGHOME_DIR"
if [ ! -s "$KEYID_FILE" ]; then
    echo "==> Creando clave GPG del archivo de DaniOS..."
    gpg --batch --quiet --gen-key <<EOF
%no-protection
Key-Type: RSA
Key-Length: 4096
Key-Usage: sign
Name-Real: DaniOS Archive
Name-Email: danielmorenovillegas2026@gmail.com
Name-Comment: Automatic signing key for the DaniOS repository
Expire-Date: 0
%commit
EOF
    gpg --batch --list-secret-keys --with-colons \
        | awk -F: '/^sec:/ {print $5; exit}' > "$KEYID_FILE"
fi
KEYID="$(cat "$KEYID_FILE")"
echo "==> Clave de firma: $KEYID"

# --- 2. paquete principal danios-apps ------------------------------
pkg="$WORK/danios-apps_${VERSION}_all"
mkdir -p "$pkg/DEBIAN" \
         "$pkg/usr/local/bin" \
         "$pkg/usr/share/danios" \
         "$pkg/usr/share/applications" \
         "$pkg/usr/share/pixmaps" \
         "$pkg/usr/share/icons/hicolor"

# binarios (sin el binario gigante de opencode, que va aparte)
for f in dani danios-ajustes danios-apariencia danios-asistente \
         danios-bienvenida danios-branding-firstboot danios-dani-escucha \
         danios-installer danios-installer-live danios-seguridad; do
    [ -f "$ROOTFS/usr/local/bin/$f" ] && install -m 0755 "$ROOTFS/usr/local/bin/$f" "$pkg/usr/local/bin/$f"
done

# datos y apps
cp -a "$ROOTFS/usr/share/danios/." "$pkg/usr/share/danios/"
rm -rf "$pkg/usr/share/danios/apps/__pycache__"

# lanzadores
cp -a "$ROOTFS/usr/share/applications"/danios-*.desktop "$pkg/usr/share/applications/"
sed -i 's|^Icon=.*|Icon=danios-logo|' "$pkg/usr/share/applications"/*.desktop

# iconos
for s in 16 24 32 48 64 128 256 512; do
    src="$ROOTFS/usr/share/icons/hicolor/${s}x${s}/apps/danios-logo.png"
    if [ -f "$src" ]; then
        mkdir -p "$pkg/usr/share/icons/hicolor/${s}x${s}/apps"
        cp "$src" "$pkg/usr/share/icons/hicolor/${s}x${s}/apps/danios-logo.png"
        cp "$src" "$pkg/usr/share/icons/hicolor/${s}x${s}/apps/danios-asistente.png"
    fi
done
[ -f "$ROOTFS/usr/share/pixmaps/danios-logo.png" ] && \
    install -m 0644 "$ROOTFS/usr/share/pixmaps/danios-logo.png" "$pkg/usr/share/pixmaps/danios-logo.png"

cat > "$pkg/DEBIAN/control" <<EOF
Package: danios-apps
Version: $VERSION
Architecture: all
Maintainer: Daniel Moreno <danielmorenovillegas2026@gmail.com>
Installed-Size: $(du -sk "$pkg" | cut -f1)
Depends: python3, python3-gi, gir1.2-gtk-3.0, espeak-ng
Section: misc
Priority: optional
Homepage: https://danielmorenovillegas2026-collab.github.io/DaniOS/
Description: Aplicaciones propias de DaniOS
 Incluye el gestor de paquetes "dani", el Centro de bienvenida,
 Ajustes rapidos, Apariencia y el asistente de voz Dani.
 .
 Se puede actualizar sin reinstalar el sistema con: sudo dani upgrade
EOF

cat > "$pkg/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e

# Seguridad por defecto: en un sistema instalado no debe quedar el
# autologin del modo Live. En Live no se toca nada (no hay clave).
if ! grep -qw 'boot=live' /proc/cmdline 2>/dev/null && [ ! -d /run/live ]; then
    rm -f /etc/lightdm/lightdm.conf.d/50-danios-live.conf
    rm -f /etc/sudoers.d/010-danios-live
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi
exit 0
EOF

cat > "$pkg/DEBIAN/conffiles" <<'EOF'
EOF
rm -f "$pkg/DEBIAN/conffiles"
chmod 0755 "$pkg/DEBIAN/postinst"

mkdir -p "$REPO/pool/main/d"
dpkg-deb --root-owner-group -Zxz --build "$pkg" "$REPO/pool/main/d/" >/dev/null
echo "==> danios-apps_${VERSION}_all.deb ($(du -h "$REPO/pool/main/d/danios-apps_${VERSION}_all.deb" | cut -f1))"

# --- 3. paquete que instala el repositorio ------------------------
rpkg="$WORK/danios-repo_1.0_all"
mkdir -p "$rpkg/DEBIAN" "$rpkg/etc/apt/sources.list.d" "$rpkg/usr/share/keyrings"
gpg --batch --yes --armor --export "$KEYID" > "$rpkg/usr/share/keyrings/danios-archive-keyring.asc"
cat > "$rpkg/DEBIAN/control" <<EOF
Package: danios-repo
Version: 1.0
Architecture: all
Maintainer: Daniel Moreno <danielmorenovillegas2026@gmail.com>
Depends: apt, gnupg
Section: admin
Priority: optional
Homepage: https://danielmorenovillegas2026-collab.github.io/DaniOS/
Description: Repositorio oficial de DaniOS
 Anade la clave de firma y el origen de paquetes de DaniOS, de modo
 que las aplicaciones del sistema se puedan actualizar sin reinstalar.
EOF
cat > "$rpkg/etc/apt/sources.list.d/danios.list" <<EOF
deb [signed-by=/usr/share/keyrings/danios-archive-keyring.asc] https://danielmorenovillegas2026-collab.github.io/DaniOS/repo/ $CODENAME $COMPONENT
EOF
dpkg-deb --root-owner-group -Zxz --build "$rpkg" "$REPO/danios-repo_1.0_all.deb" >/dev/null

# --- 4. índices del repositorio -----------------------------------
BIN="$REPO/dists/$CODENAME/$COMPONENT/binary-$ARCH"
mkdir -p "$BIN"
(
    cd "$REPO"
    apt-ftparchive packages pool > "dists/$CODENAME/$COMPONENT/binary-$ARCH/Packages"
    gzip -9 -c "dists/$CODENAME/$COMPONENT/binary-$ARCH/Packages" \
        > "dists/$CODENAME/$COMPONENT/binary-$ARCH/Packages.gz"
    apt-ftparchive \
        -o APT::FTPArchive::Release::Origin="DaniOS" \
        -o APT::FTPArchive::Release::Label="DaniOS" \
        -o APT::FTPArchive::Release::Suite="$CODENAME" \
        -o APT::FTPArchive::Release::Codename="$CODENAME" \
        -o APT::FTPArchive::Release::Architectures="$ARCH" \
        -o APT::FTPArchive::Release::Components="$COMPONENT" \
        -o APT::FTPArchive::Release::Description="Repositorio oficial de DaniOS" \
        release "dists/$CODENAME" > "dists/$CODENAME/Release"
)

# --- 5. firma ------------------------------------------------------
gpg --batch --yes --armor --detach-sign --local-user "$KEYID" \
    -o "$REPO/dists/$CODENAME/Release.gpg" "$REPO/dists/$CODENAME/Release"
gpg --batch --yes --clearsign --local-user "$KEYID" \
    -o "$REPO/dists/$CODENAME/InRelease" "$REPO/dists/$CODENAME/Release"
gpg --batch --yes --armor --export "$KEYID" > "$REPO/danios-archive-keyring.asc"

echo
echo "Repositorio listo en: $REPO"
find "$REPO" -type f | sed "s|$REPO|docs/repo|" | sort
