#!/usr/bin/env bash
# Nelex OS — build da ISO por REMASTER da ISO oficial do Zorin OS 18 Core
#
# Como funciona (bem mais confiável que montar do zero com debootstrap):
#   1. Baixa a ISO oficial Zorin-OS-18-Core-64-bit-r3.iso (3,5 GB) de um
#      espelho oficial e confere o tamanho e o SHA256 oficial
#   2. Extrai a ISO e descompacta o casper/filesystem.squashfs
#   3. Dentro do chroot: instala o Brave, as ferramentas da Área de Pentest,
#      remove Firefox, jogos e LibreOffice, aplica o branding Nelex OS
#      (papel de parede, tema claro, Plymouth branco com a logo) e reescreve
#      o os-release para "Nelex OS"
#   4. Recria o initrd (para o Plymouth novo aparecer no boot) e o squashfs
#   5. Remonta a ISO híbrida BIOS+UEFI com xorriso, reaproveitando os
#      arquivos de boot ORIGINAIS da ISO do Zorin (nada de boot inventado)
#
# Uso (host Ubuntu 24.04, precisa de root):
#   sudo ./build/build-zorin.sh
# Saída: Nelex-OS.iso na raiz do repositório (~3 GB)
#
# Ferramentas do host (o workflow do GitHub instala todas):
#   curl xorriso squashfs-tools imagemagick python3
#
# Área de Pentest: as ferramentas servem SOMENTE para testar a própria
# rede Wi-Fi, com autorização. Nunca usar na rede de outra pessoa.

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuração
# ---------------------------------------------------------------------------
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$REPO_ROOT/.build"
ISO_ROOT="$BUILD_DIR/iso-root"       # conteúdo extraído da ISO do Zorin
SQUASH_ROOT="$BUILD_DIR/squashfs-root"
ISO_NAME="Nelex-OS.iso"
ISO_PATH="$REPO_ROOT/$ISO_NAME"
ZORIN_ISO_NAME="Zorin-OS-18-Core-64-bit-r3.iso"
ZORIN_ISO_PATH="$BUILD_DIR/$ZORIN_ISO_NAME"
# SHA256 oficial do r3, publicado em SHA256SUMS.txt no espelho ibiblio
ZORIN_SHA256="09959ce793b8a065b70207e46cd646b1de805fc7e0bad925ce28df6e04b7f807"
ZORIN_URLS=(
  "https://distro.ibiblio.org/zorinos/18/$ZORIN_ISO_NAME"
  "https://mirrors.kernel.org/zorinos-isos/18/$ZORIN_ISO_NAME"
)
MIN_ISO_BYTES=3000000000   # a ISO oficial tem 3.787.948.032 bytes

if [ "$(id -u)" -ne 0 ]; then
  echo "ERRO: rode como root: sudo $0" >&2
  exit 1
fi

echo "==> Nelex OS — remaster da ISO oficial Zorin OS 18 Core"
echo "    Repositório: $REPO_ROOT"
echo "    Saída:       $ISO_PATH"

# Espaço livre: ISO (3,5 GB) + extração + squashfs descompactado (~9 GB)
# + novo squashfs + ISO final. O workflow libera espaço antes de rodar.
echo "    Espaço livre: $(df -h "$REPO_ROOT" | awk 'NR==2 {print $4}')"

# ---------------------------------------------------------------------------
# 1. Baixar a ISO oficial do Zorin OS 18 Core (com espelho de reserva)
# ---------------------------------------------------------------------------
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

download_zorin() {
  local url="$1"
  echo "==> [1/6] Baixando $url ..."
  curl -L --retry 3 --retry-delay 10 --connect-timeout 30 \
    -o "$ZORIN_ISO_PATH" "$url" || return 1
  local size
  size="$(stat -c%s "$ZORIN_ISO_PATH" 2>/dev/null || echo 0)"
  echo "    Baixado: $size bytes"
  [ "$size" -gt "$MIN_ISO_BYTES" ] || { echo "    Arquivo pequeno demais — download incompleto" >&2; return 1; }
  echo "    Conferindo SHA256 oficial..."
  echo "$ZORIN_SHA256  $ZORIN_ISO_PATH" | sha256sum -c - || return 1
  echo "    SHA256 OK."
  return 0
}

DOWNLOADED=0
for url in "${ZORIN_URLS[@]}"; do
  if download_zorin "$url"; then
    DOWNLOADED=1
    break
  fi
  echo "    Falhou nesse espelho, tentando o próximo..." >&2
  rm -f "$ZORIN_ISO_PATH"
done
[ "$DOWNLOADED" -eq 1 ] || { echo "ERRO: não foi possível baixar a ISO oficial do Zorin de nenhum espelho" >&2; exit 1; }

# ---------------------------------------------------------------------------
# 2. Extrair a ISO e descompactar o squashfs
# ---------------------------------------------------------------------------
echo "==> [2/6] Extraindo a ISO e descompactando o sistema..."
mkdir -p "$ISO_ROOT"
xorriso -osirrox on -indev "$ZORIN_ISO_PATH" -extract / "$ISO_ROOT" >/dev/null
# A ISO baixada não é mais necessária: os arquivos de boot já estão em iso-root
rm -f "$ZORIN_ISO_PATH"

SQUASHFS="$ISO_ROOT/casper/filesystem.squashfs"
[ -f "$SQUASHFS" ] || { echo "ERRO: casper/filesystem.squashfs não encontrado na ISO do Zorin" >&2; ls -R "$ISO_ROOT" | head -50; exit 1; }
echo "    Arquivos de boot da ISO original:"
ls "$ISO_ROOT/boot/grub/" 2>/dev/null | head -20 || true
ls "$ISO_ROOT/EFI/BOOT/" 2>/dev/null | head || true

unsquashfs -d "$SQUASH_ROOT" "$SQUASHFS" >/dev/null
# O squashfs original não é mais necessário: o novo vai substituí-lo
rm -f "$SQUASHFS"
echo "    Sistema descompactado: $(du -sh "$SQUASH_ROOT" | cut -f1)"

# ---------------------------------------------------------------------------
# 3. Customização dentro do chroot
# ---------------------------------------------------------------------------
echo "==> [3/6] Customizando o sistema dentro do chroot..."

mount --bind /dev "$SQUASH_ROOT/dev" || true
mount -t proc proc "$SQUASH_ROOT/proc" || true
mount -t sysfs sysfs "$SQUASH_ROOT/sys" || true
mount --bind /run "$SQUASH_ROOT/run" || true
# O resolv.conf do runner é um link simbólico e o do squashfs pode apontar
# para o mesmo arquivo — remover o destino antes de copiar, senão o cp
# falha com "are the same file" e derruba o build inteiro.
rm -f "$SQUASH_ROOT/etc/resolv.conf"
cp /etc/resolv.conf "$SQUASH_ROOT/etc/resolv.conf"

cleanup_mounts() {
  # Desmontagem preguiçosa (-l): o umount normal falha quando o ponto ainda
  # está ocupado, e aí o rm -rf final quebra com "Operation not permitted"
  # nos arquivos de /sys. O -l solta o ponto na hora e limpa quando desocupa.
  umount -l "$SQUASH_ROOT/run" 2>/dev/null || true
  umount -l "$SQUASH_ROOT/dev" 2>/dev/null || true
  umount -l "$SQUASH_ROOT/proc" 2>/dev/null || true
  umount -l "$SQUASH_ROOT/sys" 2>/dev/null || true
  sleep 2
}
trap cleanup_mounts EXIT

# Branding que vai para dentro do chroot
mkdir -p "$SQUASH_ROOT/tmp/nelex-branding"
cp "$REPO_ROOT/branding/nelex-os-logo-v2.jpg" "$SQUASH_ROOT/tmp/nelex-branding/logo.jpg"
cp "$REPO_ROOT/wallpaper/nelex-os-wallpaper-v2.jpg" "$SQUASH_ROOT/tmp/nelex-branding/wallpaper.jpg"
cp -r "$REPO_ROOT/plymouth" "$SQUASH_ROOT/tmp/nelex-branding/plymouth"

cat > "$SQUASH_ROOT/tmp/customize.sh" <<'CUSTOMIZE_EOF'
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
# os-release com o nome Nelex OS (ID_LIKE mantém ubuntu/debian p/ compatibilidade)
cat > /etc/os-release <<'EOF'
NAME="Nelex OS"
PRETTY_NAME="Nelex OS 18 (Zorin OS - Ubuntu 24.04 LTS)"
ID=nelex-os
ID_LIKE="ubuntu debian"
VERSION_ID="18"
VERSION="18 (Zorin OS)"
VERSION_CODENAME=noble
UBUNTU_CODENAME=noble
HOME_URL="https://github.com/DevJosueflores/Nelex-OS"
EOF
# O lsb-release, se existir, acompanha o os-release
[ -f /etc/lsb-release ] && sed -i \
  -e 's/^DISTRIB_ID=.*/DISTRIB_ID=Nelex OS/' \
  -e 's/^DISTRIB_DESCRIPTION=.*/DISTRIB_DESCRIPTION="Nelex OS 18"/' \
  /etc/lsb-release || true

# --- Navegador padrão: Brave (Firefox fora) --------------------------------
apt-get update
apt-get install -y --no-install-recommends gnupg ca-certificates curl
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

# Atalho "Área de Pentest" no menu
mkdir -p /usr/share/applications /usr/share/desktop-directories
cat > /usr/share/desktop-directories/nelex-pentest.directory <<'EOF'
[Desktop Entry]
Type=Directory
Name=Área de Pentest
Comment=Ferramentas para testar a sua própria rede Wi-Fi, com autorização
Icon=network-wireless
EOF

# --- Leveza: remover Firefox, jogos e LibreOffice ---------------------------
# Tudo tolerante: só remove o que estiver instalado. O LibreOffice é o maior
# ganho de espaço (cerca de 600 MB) e empurra a ISO de 3,5 GB para ~3 GB.
apt-get purge -y firefox libreoffice* gnome-games* aisleriot \
  gnome-mahjongg gnome-mines gnome-sudoku gnome-chess gnome-klotski \
  gnome-robots gnome-tetravex gnome-taquin gnome-nibbles \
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
fi

# --- Limpeza final dentro do chroot -----------------------------------------
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /var/log/*.log /root/.cache
truncate -s 0 /etc/machine-id 2>/dev/null || true
CUSTOMIZE_EOF

chmod +x "$SQUASH_ROOT/tmp/customize.sh"
chroot "$SQUASH_ROOT" /tmp/customize.sh

# --- initrd novo (o Plymouth novo só aparece no boot se estiver no initrd) ---
echo "==> [3/6] Recriando o initrd com o tema Plymouth do Nelex OS..."
if chroot "$SQUASH_ROOT" update-initramfs -u -k all 2>/tmp/initramfs.log; then
  NEW_INITRD="$(ls -t "$SQUASH_ROOT/boot/initrd.img-"* 2>/dev/null | head -n 1)"
  if [ -n "$NEW_INITRD" ]; then
    cp "$NEW_INITRD" "$ISO_ROOT/casper/initrd"
    echo "    initrd atualizado: $(basename "$NEW_INITRD")"
  fi
else
  echo "    AVISO: update-initramfs falhou — mantendo o initrd original (a tela de boot pode continuar com o tema do Zorin)" >&2
  tail -5 /tmp/initramfs.log >&2 || true
fi

# Desmontar antes de compactar: o squashfs não pode incluir /proc, /sys e /dev
cleanup_mounts
trap - EXIT

# ---------------------------------------------------------------------------
# 4. Manifesto, tamanho e novo squashfs (xz)
# ---------------------------------------------------------------------------
echo "==> [4/6] Recriando o filesystem.squashfs (xz, pode demorar)..."
chroot "$SQUASH_ROOT" dpkg-query -W --showformat='${Package}\t${Version}\n' > "$ISO_ROOT/casper/filesystem.manifest" || true
cp "$ISO_ROOT/casper/filesystem.manifest" "$ISO_ROOT/casper/filesystem.manifest-desktop" || true
du -sx --block-size=1 "$SQUASH_ROOT" | cut -f1 > "$ISO_ROOT/casper/filesystem.size"

mksquashfs "$SQUASH_ROOT" "$ISO_ROOT/casper/filesystem.squashfs" \
  -comp xz -noappend -wildcards \
  -e proc/* sys/* dev/* run/* tmp/nelex-branding

# ---------------------------------------------------------------------------
# 5. Ajustes de boot na ISO e remontagem híbrida BIOS+UEFI
# ---------------------------------------------------------------------------
echo "==> [5/6] Remontando a ISO com os arquivos de boot originais do Zorin..."

# Boot silencioso também no menu do live: acrescenta quiet splash nas
# linhas linux do grub.cfg da ISO (se já houver, não duplica).
# Atenção: as linhas terminam com " ---" (separador kernel/init) — os
# parâmetros têm que ir ANTES dele, senão o kernel não os recebe.
GRUB_CFG="$ISO_ROOT/boot/grub/grub.cfg"
if [ -f "$GRUB_CFG" ]; then
  sed -i -E '/^[[:space:]]*linux[[:space:]]/ { /quiet splash/! s/ ---/ quiet splash loglevel=3 ---/; /quiet splash/! s/$/ quiet splash loglevel=3/ }' "$GRUB_CFG"
fi
# O txt.cfg do isolinux (se existir em ISOs antigas) acompanha o mesmo ajuste
[ -f "$ISO_ROOT/isolinux/txt.cfg" ] && \
  sed -i -E '/append/ { /quiet splash/! s/$/ quiet splash loglevel=3/ }' "$ISO_ROOT/isolinux/txt.cfg" || true
# Identificação do disco live
echo "Nelex OS 18 - Release amd64" > "$ISO_ROOT/.disk/info" 2>/dev/null || true

# Detectar os arquivos de boot ORIGINAIS e montar o comando xorriso certo.
# Zorin 18 (Ubuntu 24.04) usa GRUB, sem isolinux: BIOS via
# boot/grub/i386-pc/eltorito.img e UEFI via boot/grub/efi.img.
BIOS_IMG="$ISO_ROOT/boot/grub/i386-pc/eltorito.img"
EFI_IMG="$ISO_ROOT/boot/grub/efi.img"
[ -f "$ISO_ROOT/boot/grub/i386-pc/eltorito.img" ] || BIOS_IMG=""
[ -f "$ISO_ROOT/boot/grub/efi.img" ] || EFI_IMG=""
# Fallback: imagem EFI em EFI/BOOT (algumas ISOs Ubuntu a trazem solta)
if [ -z "$EFI_IMG" ] && [ -f "$ISO_ROOT/EFI/BOOT/bootx64.efi" ]; then
  EFI_IMG="$ISO_ROOT/EFI/BOOT/bootx64.efi"
fi
echo "    BIOS El Torito: ${BIOS_IMG:-ausente}"
echo "    EFI:            ${EFI_IMG:-ausente}"
if [ -z "$BIOS_IMG" ] && [ -z "$EFI_IMG" ]; then
  echo "ERRO: nenhum arquivo de boot encontrado na ISO original" >&2
  find "$ISO_ROOT/boot" "$ISO_ROOT/EFI" -maxdepth 3 -type f 2>/dev/null | head -40
  exit 1
fi

XORRISO_ARGS=(-as mkisofs -r -V "Nelex OS" -o "$ISO_PATH" -J -l)
if [ -n "$BIOS_IMG" ]; then
  XORRISO_ARGS+=(-b boot/grub/i386-pc/eltorito.img -no-emul-boot
    -boot-load-size 4 -boot-info-table --grub2-boot-info)
fi
if [ -n "$EFI_IMG" ]; then
  # -e precisa do caminho RELATIVO dentro da ISO
  EFI_REL="${EFI_IMG#$ISO_ROOT/}"
  XORRISO_ARGS+=(-eltorito-alt-boot -e "$EFI_REL" -no-emul-boot --grub2-boot-info)
fi
XORRISO_ARGS+=("$ISO_ROOT")

xorriso "${XORRISO_ARGS[@]}"

# ---------------------------------------------------------------------------
# 6. Resultado
# ---------------------------------------------------------------------------
echo "==> [6/6] ISO pronta:"
ls -lh "$ISO_PATH"
echo "    Tamanho: $(du -h "$ISO_PATH" | cut -f1)"
echo "    SHA256:  $(sha256sum "$ISO_PATH" | cut -d' ' -f1)"
echo ""
echo "Para testar numa VM: qemu-system-x86_64 -m 4096 -cdrom $ISO_PATH -boot d"
echo "Para gravar no pendrive: Balena Etcher ou Rufus, pendrive de 8 GB ou mais."

# ---------------------------------------------------------------------------
# Limpeza
# ---------------------------------------------------------------------------
echo "==> Limpando arquivos temporários..."
cleanup_mounts
# Garantir que nenhum ponto continua montado antes do rm — se ainda estiver
# montado, o rm quebra com "Operation not permitted" em /sys.
for m in run dev proc sys; do
  if mountpoint -q "$SQUASH_ROOT/$m" 2>/dev/null; then
    umount -lf "$SQUASH_ROOT/$m" 2>/dev/null || true
  fi
done
sleep 1
rm -rf "$BUILD_DIR" || { echo "AVISO: não consegui limpar $BUILD_DIR por completo (arquivos montados), seguindo sem falhar o build."; }
echo "OK — Nelex OS pronto: $ISO_PATH"
