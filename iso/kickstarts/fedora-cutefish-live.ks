# Fedora Cutefish Live/Install ISO prototype
# Target: Fedora 45 x86_64
# Internal prototype only; not a release Kickstart until package and licensing gates pass.
#version=DEVEL

lang en_US.UTF-8
keyboard --xlayouts=us
timezone Etc/UTC --utc
network --bootproto=dhcp --device=link --activate
firewall --enabled --service=mdns
selinux --enforcing
rootpw --lock
firstboot --enable

url --url=https://download.fedoraproject.org/pub/fedora/linux/releases/45/Everything/x86_64/os/
repo --name=fedora-updates --baseurl=https://download.fedoraproject.org/pub/fedora/linux/updates/45/Everything/x86_64/
repo --name=fedora-cutefish --baseurl=https://download.copr.fedorainfracloud.org/results/ikarelin/fedora-cutefish/fedora-45-x86_64/

# livemedia-creator image composition directives
shutdown
bootloader --location=none
clearpart --all --initlabel
reqpart
part / --size=10240 --grow

%packages
@core
@anaconda-tools
@printing
@multimedia
anaconda
anaconda-webui
anaconda-install-env-deps
anaconda-live
dracut-live
livesys-scripts
initial-setup
initial-setup-gui
# Generic Wayland backend runs Initial Setup independently of the Cutefish DM.
# Do not use initial-setup-gui-wayland-cosmic: it requires cosmic-comp.
initial-setup-gui-wayland-generic
kernel
kernel-modules
kernel-modules-extra
shim-x64
grub2-efi-x64
grub2-efi-x64-cdboot
efibootmgr
NetworkManager
NetworkManager-wifi
xorg-x11-server-Xwayland
plymouth-scripts
plymouth-plugin-script
cutefish-desktop
cutefish-plymouth-theme

# Daily-use applications selected for the first ISO.
chromium
mc
flatpak
fwupd
bluez

# Everyday peripheral, archive, scanning and screenshot utilities.
system-config-printer
sane-airscan
sane-backends
simple-scan
xarchiver
7zip
unar
unzip
zip
flameshot
grim
slurp
wl-clipboard

# Fedora opt-in third-party repository infrastructure; repositories stay disabled
# until the user explicitly accepts them in the Cutefish first-run flow.
fedora-third-party
fedora-workstation-repositories
fedora-flathub-remote

# Broad locale, font and input-method coverage.
glibc-all-langpacks
google-noto-fonts-all
google-noto-color-emoji-fonts
ibus
ibus-gtk3
ibus-gtk4
ibus-typing-booster

# Qt-based PolicyKit agent; Fedora's LXQt autostart entry is LXQt-only, so
# enable the same agent explicitly for the Cutefish session below.
lxqt-policykit

-@dial-up
-@standard
%end

%post --erroronfail
set -eu

# The root partition is only a build-time input for livemedia-creator. The
# Live session mounts its root through dracut's root=live:... overlay, so the
# UUID=/ entry generated for the temporary build filesystem is invalid there
# and makes systemd-remount-fs fail. Anaconda generates a fresh fstab for the
# installed target, so disable only this root entry in the Live image.
awk '$2 == "/" { print "# disabled for Fedora Cutefish Live: " $0; next } { print }' /etc/fstab > /etc/fstab.cutefish-live
mv /etc/fstab.cutefish-live /etc/fstab
if awk '$2 == "/" && $1 !~ /^#/ { found=1 } END { exit !found }' /etc/fstab; then
    echo "A root filesystem entry remains in the Fedora Cutefish Live /etc/fstab" >&2
    exit 1
fi

# livesys.service creates the passwordless liveuser before the display manager starts.
# Cutefish DM performs the one-time live-session autologin.
cat > /etc/cutefish-dm.conf <<'CUTEDM_EOF'
[Autologin]
User=liveuser
Session=cutefish-wayland
Relogin=true
CUTEDM_EOF

# Do not run a GNOME/KDE-specific livesys session hook.
printf 'livesys_session=""\n' > /etc/sysconfig/livesys

# Hide Anaconda's account page: the first user is created by Initial Setup.
# Use Chromium as the embedded browser for Anaconda WebUI.
mkdir -p /etc/anaconda/conf.d /etc/xdg
cat > /etc/anaconda/conf.d/90-cutefish.conf <<'ANACONDA_EOF'
[User Interface]
hidden_webui_pages =
    anaconda-screen-accounts
webui_web_engine = chromium-browser
ANACONDA_EOF

# Start the Qt PolicyKit agent in Cutefish. The package's own desktop file is
# OnlyShowIn=LXQt, so provide a Cutefish-specific autostart entry.
cat > /etc/xdg/autostart/cutefish-polkit-agent.desktop <<'POLKIT_EOF'
[Desktop Entry]
Type=Application
Name=Cutefish PolicyKit Authentication Agent
TryExec=/usr/libexec/lxqt-policykit-agent
Exec=/usr/libexec/lxqt-policykit-agent
OnlyShowIn=Cutefish;
NoDisplay=true
POLKIT_EOF

# Set Chromium as the default browser for newly created users.
cat > /etc/xdg/mimeapps.list <<'MIME_EOF'
[Default Applications]
x-scheme-handler/http=chromium-browser.desktop
x-scheme-handler/https=chromium-browser.desktop
text/html=chromium-browser.desktop
application/xhtml+xml=chromium-browser.desktop
MIME_EOF

# Start Cutefish on graphical boot and make its Plymouth theme the system default.
systemctl enable cutefish-dm.service
systemctl set-default graphical.target
plymouth-set-default-theme --rebuild-initrd cutefish-logo
test "$(plymouth-set-default-theme)" = cutefish-logo

# Install the launcher system-wide, but place it only in the transient liveuser
# home. Do not put it in /etc/skel: the first real user is created after install.
mkdir -p /usr/share/applications /var/lib/livesys
cat > /usr/share/applications/fedora-cutefish-installer.desktop <<'DESKTOP_EOF'
[Desktop Entry]
Type=Application
Name=Install Fedora Cutefish
Comment=Install Fedora Cutefish on this computer
Exec=liveinst
Icon=anaconda
Terminal=false
Categories=System;
DESKTOP_EOF
cat > /var/lib/livesys/livesys-session-extra <<'LIVESYS_EOF'
if [ -d /home/liveuser ]; then
    mkdir -p /home/liveuser/Desktop
    cp /usr/share/applications/fedora-cutefish-installer.desktop /home/liveuser/Desktop/
    chmod 0755 /home/liveuser/Desktop/fedora-cutefish-installer.desktop
fi
LIVESYS_EOF
chmod 0755 /var/lib/livesys/livesys-session-extra

# The Live image needs autologin as liveuser. Anaconda copies this file to the
# installed system, where a one-shot cleanup removes it after Initial Setup.
cat > /etc/systemd/system/cutefish-live-autologin-cleanup.service <<'CLEANUP_EOF'
[Unit]
Description=Remove temporary Cutefish Live autologin from installed systems
After=initial-setup.service
Before=display-manager.service
ConditionKernelCommandLine=!rd.live.image
ConditionPathExists=/etc/cutefish-dm.conf

[Service]
Type=oneshot
ExecStart=/usr/bin/rm -f /etc/cutefish-dm.conf

[Install]
WantedBy=graphical.target
CLEANUP_EOF
systemctl enable cutefish-live-autologin-cleanup.service
%end
