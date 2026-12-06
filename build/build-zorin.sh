#!/usr/bin/env bash
# Nelex OS — build da ISO a partir da base Zorin OS 18 (Ubuntu 24.04 LTS)
#
# Como funciona:
#   1. debootstrap cria um Ubuntu 24.04 (noble) mínimo
#   2. dentro do chroot, adiciona os repositórios oficiais do Zorin OS
#      (PPAs zorinos/stable, patches, apps e drivers, no Launchpad)
#   3. instala o metapacote zorin-os-desktop (GNOME do Zorin), o Brave,
#      as ferramentas da Área de Pentest e o tema/branding do Nelex OS
#   4. remove Firefox, jogos e LibreOffice para a ISO ficar leve (~3 GB)
#   5. compacta tudo em squashfs (xz) e gera uma ISO híbrida BIOS+UEFI
#      com grub-mkrescue
#
# Uso (host Ubuntu 24.04, precisa de root):
#   sudo ./build/build-zorin.sh
# Saída: Nelex-OS.iso na raiz do repositório
#
# Ferramentas do host (o workflow do GitHub instala todas):
#   debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin
#   mtools dosfstools imagemagick python3
#
# Área de Pentest: as ferramentas servem SOMENTE para testar a própria
# rede Wi-Fi, com autorização. Nunca usar na rede de outra pessoa.

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuração
# ---------------------------------------------------------------------------
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$REPO_ROOT/.build"
CHROOT="$BUILD_DIR/chroot"
IMAGE="$BUILD_DIR/image"
ISO_NAME="Nelex-OS.iso"
ISO_PATH="$REPO_ROOT/$ISO_NAME"
CODENAME="noble"          # Ubuntu 24.04 LTS (base do Zorin OS 18)
ARCH="amd64"
UBUNTU_MIRROR="http://archive.ubuntu.com/ubuntu"
HOSTNAME="nelex-os"

if [ "$(id -u)" -ne 0 ]; then
  echo "ERRO: rode como root: sudo $0" >&2
  exit 1
fi

echo "==> Nelex OS — build a partir do Zorin OS 18 (Ubuntu 24.04 LTS)"
echo "    Repositório: $REPO_ROOT"
echo "    Saída:       $ISO_PATH"

# ---------------------------------------------------------------------------
# 1. Limpeza de build anterior e debootstrap
# ---------------------------------------------------------------------------
rm -rf "$BUILD_DIR"
mkdir -p "$CHROOT" "$IMAGE"

echo "==> [1/7] debootstrap Ubuntu $CODENAME ($ARCH)..."
debootstrap --arch="$ARCH" --variant=minbase "$CODENAME" "$CHROOT" "$UBUNTU_MIRROR"

mount --bind /dev "$CHROOT/dev" || true
mount -t proc proc "$CHROOT/proc" || true
mount -t sysfs sysfs "$CHROOT/sys" || true
cp /etc/resolv.conf "$CHROOT/etc/resolv.conf"

cleanup_mounts() {
  umount "$CHROOT/dev" 2>/dev/null || true
  umount "$CHROOT/proc" 2>/dev/null || true
  umount "$CHROOT/sys" 2>/dev/null || true
}
trap cleanup_mounts EXIT

# ---------------------------------------------------------------------------
# 2. Customização dentro do chroot
# ---------------------------------------------------------------------------
echo "==> [2/7] Customizando o sistema dentro do chroot..."

# Branding que vai para dentro do chroot
mkdir -p "$CHROOT/tmp/nelex-branding"
cp "$REPO_ROOT/branding/nelex-os-logo-v2.jpg" "$CHROOT/tmp/nelex-branding/logo.jpg"
cp "$REPO_ROOT/wallpaper/nelex-os-wallpaper-v2.jpg" "$CHROOT/tmp/nelex-branding/wallpaper.jpg"
cp -r "$REPO_ROOT/plymouth" "$CHROOT/tmp/nelex-branding/plymouth"

cat > "$CHROOT/tmp/customize.sh" <<'CUSTOMIZE_EOF'
#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
export HOME=/root

# --- Identidade Nelex OS ---------------------------------------------------
echo "nelex-os" > /etc/hostname
cat > /etc/hosts <<EOF
127.0.0.1 localhost nelex-os
::1       localhost ip6-localhost ip6-loopback
EOF
# os-release com o nome Nelex OS (mantém o ID Ubuntu para compatibilidade)
sed -i \
  -e 's/^NAME=.*/NAME="Nelex OS"/' \
  -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Nelex OS 18 (Zorin OS - Ubuntu 24.04 LTS)"/' \
  -e 's/^ID=.*/ID=nelex-os/' \
  -e 's/^ID_LIKE=.*/ID_LIKE="ubuntu debian"/' \
  -e 's/^VERSION_ID=.*/VERSION_ID="18"/' \
  /etc/os-release
grep -q '^ID=nelex-os' /etc/os-release || echo 'ID=nelex-os' >> /etc/os-release

# --- Base: repositórios Ubuntu + Zorin OS ----------------------------------
apt-get update
apt-get install -y --no-install-recommends \
  software-properties-common gnupg ca-certificates curl wget \
  sudo locales keyboard-configuration console-setup \
  initramfs-tools dbus

# PPAs oficiais do Zorin OS (Launchpad) — a chave GPG vem junto
add-apt-repository -y ppa:zorinos/stable
add-apt-repository -y ppa:zorinos/patches
add-apt-repository -y ppa:zorinos/apps
add-apt-repository -y ppa:zorinos/drivers
apt-get update

# --- Kernel, live e instalador ---------------------------------------------
apt-get install -y \
  linux-generic \
  casper ubiquity ubiquity-frontend-gtk \
  grub-pc grub-efi-amd64 \
  plymouth plymouth-theme-ubuntu-logo \
  network-manager gnome-keyring

# --- Desktop Zorin OS (GNOME) ----------------------------------------------
# zorin-os-desktop é o metapacote oficial do desktop do Zorin OS 18.
# Se o nome mudar numa versão futura do PPA, o build falha aqui e o log
# do GitHub Actions mostra o erro — é o ponto a conferir primeiro.
apt-get install -y zorin-os-desktop zorin-appearance

# --- Navegador padrão: Brave (Firefox fora) --------------------------------
curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg \
  https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg arch=amd64] https://brave-browser-apt-release.s3.brave.com/ stable main" \
  > /etc/apt/sources.list.d/brave-browser-release.list
apt-get update
apt-get install -y brave-browser

# Brave como navegador padrão para novos usuários
mkdir -p /etc/skel/.config
cat > /etc/skel/.config/mimeapps.list <<'EOF'
[Default Applications]
x-scheme-handler/http=brave-browser.desktop
x-scheme-handler/https=brave-browser.desktop
text/html=brave-browser.desktop
application/xhtml+xml=brave-browser.desktop
EOF

# --- Tema claro e luxuoso (padrão GNOME/Zorin) ------------------------------
# Tema claro, papel de parede Nelex e Brave fixado no dock, para novos usuários.
mkdir -p /usr/share/glib-2.0/schemas
cat > /usr/share/glib-2.0/schemas/90-nelex.gschema.override <<'EOF'
[org.gnome.desktop.interface]
color-scheme='prefer-light'
gtk-theme='ZorinBlue-Light'
icon-theme='ZorinBlue-Light'

[org.gnome.desktop.background]
picture-uri='file:///usr/share/backgrounds/nelex-os-wallpaper.jpg'
picture-uri-dark='file:///usr/share/backgrounds/nelex-os-wallpaper.jpg'
picture-options='zoom'

[org.gnome.desktop.screensaver]
picture-uri='file:///usr/share/backgrounds/nelex-os-wallpaper.jpg'

[org.gnome.shell]
favorite-apps=['brave-browser.desktop', 'org.gnome.Nautilus.desktop', 'org.gnome.Terminal.desktop', 'org.gnome.Settings.desktop']
EOF
glib-compile-schemas /usr/share/glib-2.0/schemas || true

# --- Área de Pentest (só para a PRÓPRIA rede, com autorização) --------------
# Instala um por um: se um pacote não existir no Ubuntu 24.04, o build
# avisa e segue — nenhum pacote sozinho pode derrubar a ISO.
install_optional() {
  for pkg in "$@"; do
    if apt-get install -y --no-install-recommends "$pkg"; then
      echo "  + $pkg"
    else
      echo "  AVISO: pacote não instalado (não existe no noble?): $pkg" >&2
    fi
  done
}
install_optional \
  aircrack-ng reaver wifite pixiewps bully mdk4 hcxdumptool hcxtools \
  cowpatty iw wireless-tools \
  nmap wireshark tcpdump net-tools \
  hashcat john hydra sqlmap nikto

# Atalho "Área de Pentest" no menu (pasta com as ferramentas)
mkdir -p /usr/share/applications /usr/share/desktop-directories
cat > /usr/share/desktop-directories/nelex-pentest.directory <<'EOF'
[Desktop Entry]
Type=Directory
Name=Área de Pentest
Comment=Ferramentas para testar a sua própria rede Wi-Fi, com autorização
Icon=network-wireless
EOF
# Cada ferramenta aparece no menu normal de aplicativos; o diretório agrupa
# a categoria no lançador do GNOME.

# --- Leveza: remover Firefox, jogos e LibreOffice ---------------------------
apt-get purge -y firefox libreoffice* gnome-games* aisleriot \
  gnome-mahjongg gnome-mines gnome-sudoku gnome-chess gnome-klotski \
  gnome-robots gnome-tetravex gnome-taquin gnome-nibbles gnome-robots \
  cheese rhythmbox totem thunderbird transmission-gtk 2>/dev/null || true
apt-get autoremove -y --purge || true

# --- Branding: papel de parede, Plymouth branco com a logo ------------------
mkdir -p /usr/share/backgrounds
cp /tmp/nelex-branding/wallpaper.jpg /usr/share/backgrounds/nelex-os-wallpaper.jpg

# Plymouth: tema nelex-os (fundo branco, logo no centro, sem barra, sem texto)
THEME_DIR=/usr/share/plymouth/themes/nelex-os
mkdir -p "$THEME_DIR"
cp /tmp/nelex-branding/plymouth/nelex-os.plymouth "$THEME_DIR/nelex-os.plymouth"
cp /tmp/nelex-branding/plymouth/nelex-os.script "$THEME_DIR/nelex-os.script"
# A logo do Plymouth precisa ser PNG — converter a JPG oficial
if command -v convert >/dev/null 2>&1; then
  convert /tmp/nelex-branding/logo.jpg -resize 800x800 -background white -flatten "$THEME_DIR/logo.png"
elif python3 -c "import PIL" 2>/dev/null; then
  python3 - "$THEME_DIR/logo.png" <<'PYEOF'
import sys
from PIL import Image
img = Image.open("/tmp/nelex-branding/logo.jpg").convert("RGB")
img.thumbnail((800, 800))
bg = Image.new("RGB", img.size, "white")
bg.paste(img, (0, 0))
bg.save(sys.argv[1], "PNG")
PYEOF
else
  echo "AVISO: sem convert nem PIL — copiando a JPG como logo.png (o Plymouth pode não exibi-la)" >&2
  cp /tmp/nelex-branding/logo.jpg "$THEME_DIR/logo.png"
fi
plymouth-set-default-theme nelex-os || true

# Boot limpo, estilo Windows: sem texto do kernel, só a logo
if [ -f /etc/default/grub ]; then
  sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 systemd.show_status=false"/' /etc/default/grub
  grep -q '^GRUB_CMDLINE_LINUX_DEFAULT=' /etc/default/grub \
    || echo 'GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 systemd.show_status=false"' >> /etc/default/grub
  sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=2/' /etc/default/grub
fi
# Casper: o usuário do live é "ubuntu" por padrão; o instalador Ubiquity
# cria o usuário de verdade na instalação. Hostname do live:
echo "nelex-os" > /etc/hostname

# --- Limpeza final dentro do chroot -----------------------------------------
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /var/log/*.log /root/.cache
truncate -s 0 /etc/machine-id 2>/dev/null || true
rm -f /etc/resolv.conf
ln -s /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf 2>/dev/null || true
CUSTOMIZE_EOF

chmod +x "$CHROOT/tmp/customize.sh"
chroot "$CHROOT" /tmp/customize.sh

# Desmontar antes de compactar: o squashfs não pode incluir /proc, /sys e /dev
cleanup_mounts
trap - EXIT

# ---------------------------------------------------------------------------
# 3. Kernel + initrd para o live
# ---------------------------------------------------------------------------
echo "==> [3/7] Preparando kernel e initrd do live..."
mkdir -p "$IMAGE/casper" "$IMAGE/boot/grub"
KERNEL="$(ls "$CHROOT/boot/vmlinuz-"* | head -n 1)"
INITRD="$(ls "$CHROOT/boot/initrd.img-"* | head -n 1)"
[ -n "$KERNEL" ] && [ -n "$INITRD" ] || { echo "ERRO: kernel/initrd não encontrados em $CHROOT/boot" >&2; exit 1; }
cp "$KERNEL" "$IMAGE/casper/vmlinuz"
cp "$INITRD" "$IMAGE/casper/initrd"
echo "    Kernel: $(basename "$KERNEL")"

# Manifesto e tamanho do sistema (o instalador Ubiquity usa esses arquivos)
chroot "$CHROOT" dpkg-query -W --showformat='${Package}\t${Version}\n' > "$IMAGE/casper/filesystem.manifest" || true
cp "$IMAGE/casper/filesystem.manifest" "$IMAGE/casper/filesystem.manifest-desktop"
du -sx --block-size=1 "$CHROOT" | cut -f1 > "$IMAGE/casper/filesystem.size"

# ---------------------------------------------------------------------------
# 4. Squashfs (xz — o mais compacto, para mirar ~3 GB)
# ---------------------------------------------------------------------------
echo "==> [4/7] Criando filesystem.squashfs (xz, pode demorar)..."
mksquashfs "$CHROOT" "$IMAGE/casper/filesystem.squashfs" \
  -comp xz -noappend -wildcards \
  -e boot/vmlinuz-* boot/initrd.img-* \
  -e proc/* sys/* dev/* run/* \
  -e tmp/nelex-branding

# ---------------------------------------------------------------------------
# 5. GRUB (BIOS + UEFI) e ISO híbrida
# ---------------------------------------------------------------------------
echo "==> [5/7] Montando a ISO (BIOS + UEFI)..."
cat > "$IMAGE/boot/grub/grub.cfg" <<'GRUB_EOF'
set timeout=2
set default=0
set gfxmode=auto
insmod all_video
insmod gfxterm
terminal_output gfxterm

menuentry "Nelex OS" {
    linux /casper/vmlinuz boot=casper quiet splash loglevel=3 systemd.show_status=false ---
    initrd /casper/initrd
}

menuentry "Nelex OS (modo seguro)" {
    linux /casper/vmlinuz boot=casper quiet splash nomodeset ---
    initrd /casper/initrd
}
GRUB_EOF

# grub-mkrescue gera a ISO híbrida BIOS+UEFI sozinha (evita montar o
# El Torito na mão, que é o passo mais frágil do build)
grub-mkrescue -o "$ISO_PATH" "$IMAGE" -- -volid "Nelex OS"

# ---------------------------------------------------------------------------
# 6. Resultado
# ---------------------------------------------------------------------------
echo "==> [6/7] ISO pronta:"
ls -lh "$ISO_PATH"
echo "    Tamanho: $(du -h "$ISO_PATH" | cut -f1)"
echo "    SHA256:  $(sha256sum "$ISO_PATH" | cut -d' ' -f1)"
echo ""
echo "Para testar numa VM: qemu-system-x86_64 -m 4096 -cdrom $ISO_PATH -boot d"
echo "Para gravar no pendrive: Balena Etcher ou Rufus, pendrive de 8 GB ou mais."

# ---------------------------------------------------------------------------
# 7. Limpeza
# ---------------------------------------------------------------------------
echo "==> [7/7] Limpando arquivos temporários..."
rm -rf "$BUILD_DIR"
echo "OK — Nelex OS pronto: $ISO_PATH"
