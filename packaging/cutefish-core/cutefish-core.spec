Name:           cutefish-core
Version:        1.0+git20261227150122.5db7496
Release:        2%{?dist}
Summary:        Cutefish desktop session and system services
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/cutefish-core
Source0:        cutefish-core-%{version}.tar.gz

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  cutefish-framework-devel
BuildRequires:  cmake >= 3.22
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gettext
BuildRequires:  systemd-devel
BuildRequires:  libicu-devel
BuildRequires:  fontconfig-devel
BuildRequires:  wayland-devel
BuildRequires:  wayland-protocols-devel >= 1.39
BuildRequires:  ffmpeg-free-devel
BuildRequires:  libva-devel
BuildRequires:  libdrm-devel
BuildRequires:  mesa-libgbm-devel
BuildRequires:  pipewire-devel

Requires:       cutefish-framework%{?_isa}
Requires:       polkit
Requires:       systemd

%description
The Cutefish desktop session, Wayland session launcher, application runtime,
system services, policy agent and supporting integration files.

%prep
%setup -q -n core

%build
test -s SOURCE-PINS.txt
grep -F '5db7496e881c5856eef68b04cd3fad52613eb035' SOURCE-PINS.txt
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DCMAKE_INSTALL_SYSCONFDIR=%{_sysconfdir} \
    -DBUILD_TESTING=OFF
cmake --build build --parallel 2

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build
%find_lang %{name} --all-name

install -Dpm0644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%files -f %{name}.lang
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/cutefish-appruntime
%{_bindir}/cutefish-session
%{_bindir}/cutefish-wayland-session
%{_bindir}/cutefish-polkit-agent
%{_bindir}/cutefish-services
%{_libexecdir}/cutefish-*
%{_datadir}/wayland-sessions/cutefish-wayland.desktop
%{_datadir}/applications/cutefish-mimeapps.list
%{_datadir}/dbus-1/system.d/org.cutefish.*.conf
%{_datadir}/dbus-1/system-services/org.cutefish.*.service
%{_datadir}/polkit-1/actions/org.cutefish.*.policy
%{_datadir}/cutefish-services/gtk/*
%{_sysconfdir}/fonts/conf.d/56-cutefish-sans.conf
%{_prefix}/lib/systemd/system/cutefish-*.service
%{_prefix}/lib/systemd/user/xdg-document-portal.service.d/cutefish-session.conf
%{_prefix}/lib/udev/rules.d/*cutefish*
%{_prefix}/lib/modules-load.d/*cutefish*

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261227150122.5db7496-1
- Track upstream Cutefish nightly snapshot 5db7496

* Sat Dec 19 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Package pinned Cutefish session and system services for Fedora 45
- Include Wayland session, services, D-Bus and Polkit integration
