# Nelex OS — Fedora 45 KDE remaster
# Base: fedora-kde-live.ks
%include fedora-live-base.ks
%include fedora-kde.ks

# Identidade Nelex OS
%post
# Nome do sistema
echo "Nelex OS" > /etc/system-release
echo "nelex-os" > /etc/hostname
sed -i 's/Fedora/Nelex OS/g' /etc/os-release 2>/dev/null || true

# Navegador padrão: Brave
# Repositório oficial do Brave para Fedora
dnf config-manager addrepo --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo 2>/dev/null || true
dnf install -y brave-browser 2>/dev/null || true
# Brave como padrão
xdg-settings set default-web-browser brave-browser.desktop 2>/dev/null || true
mkdir -p /etc/skel/.config
cat > /etc/skel/.config/mimeapps.list <<'EOF'
[Default Applications]
x-scheme-handler/http=brave-browser.desktop
x-scheme-handler/https=brave-browser.desktop
text/html=brave-browser.desktop
EOF

# Tema claro e luxuoso no KDE (padrão para novos usuários)
cat > /etc/skel/.config/kdeglobals <<'EOF'
[General]
ColorScheme=BreezeLight
Name=Breeze Light
[WM]
activeBackground=255,255,255
EOF

# Plymouth branco com logo — boot silencioso, sem texto do kernel
plymouth-set-default-theme nelex-os || true
# Boot limpo, estilo Windows: sem letras, só a logo
grub2-editenv - set menu_auto_hide=1 boot_success=1 2>/dev/null || true
sed -i 's/GRUB_CMDLINE_LINUX="[^"]*"/GRUB_CMDLINE_LINUX="quiet splash rhgb loglevel=3 systemd.show_status=false rd.udev.log_level=3"/' /etc/default/grub 2>/dev/null || true
echo 'GRUB_CMDLINE_LINUX="quiet splash rhgb loglevel=3 systemd.show_status=false rd.udev.log_level=3"' >> /etc/default/grub 2>/dev/null || true
grub2-mkconfig -o /boot/grub2/grub.cfg 2>/dev/null || true
# Login automático opcional (desligado por padrão — ligar só se ele quiser)
# systemctl enable sddm-autologin 2>/dev/null || true

# Papel de parede oficial
mkdir -p /usr/share/wallpapers/NelexOS/contents/images/
cp /tmp/nelex-branding/wallpaper.png /usr/share/wallpapers/NelexOS/contents/images/1920x1080.png 2>/dev/null || true

# Leveza: remove TODOS os jogos e apps pesados que não usa
dnf remove -y akregator korganizer kmail konqueror \
  kde-games\* kpat kpatience kmines ksudoku kmahjongg \
  gnome-games\* 2>/dev/null || true
%end

%packages
# Navegador padrão: Brave (Firefox sai)
-brave-browser
brave-browser
-firefox
# Essencial
dolphin
konsole
kate
# Área de Pentest / Wi-Fi — estilo Wifislax, só para testar a PRÓPRIA rede, com autorização
# Wi-Fi
aircrack-ng
reaver
wifite
pixiewps
bully
mdk4
hcxdumptool
hcxtools
cowpatty
iw
wireless-tools
# Rede
nmap
wireshark
tcpdump
net-tools
# Senhas / auditoria
hashcat
john
hydra
# Web
sqlmap
nikto
# Branding Nelex OS
nelex-os-branding
%end
