Name:           xdg-desktop-portal-cutefish
Version:        1.0+git20261220120440.00b5828
Release:        1%{?dist}
Summary:        Cutefish desktop portal backend
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/xdg-desktop-portal-cutefish
Source0:        xdg-desktop-portal-cutefish-%{version}.tar.gz

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  cmake >= 3.18
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  systemd-devel
BuildRequires:  pipewire-devel
BuildRequires:  wayland-devel
BuildRequires:  wayland-protocols-devel >= 1.39
BuildRequires:  mesa-libgbm-devel
BuildRequires:  libdrm-devel
BuildRequires:  gtest-devel
BuildRequires:  dbus-daemon
BuildRequires:  dbus-tools

Requires:       cutefish-toolkit%{?_isa}
Requires:       cutefish-core
Requires:       cutefish-filemanager
Requires:       xdg-desktop-portal
Requires:       xdg-desktop-portal-gtk
Requires:       pipewire

%description
The Cutefish XDG Desktop Portal backend provides Settings, FileChooser,
AppChooser, Inhibit and ScreenCast portal interfaces for the Cutefish desktop.

%prep
%setup -q -n xdg-desktop-portal-cutefish
grep -F '00b5828a55b5f103cfbe84dc91ee7011c965b1bb' SOURCE-PINS.txt

%build
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DSYSTEMD_USER_UNIT_DIR=%{_prefix}/lib/systemd/user \
    -DBUILD_TESTING=ON
cmake --build build --parallel 2
ctest --test-dir build --output-on-failure

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build

%files
%license LICENSE
%{_libexecdir}/xdg-desktop-portal-cutefish
%{_datadir}/xdg-desktop-portal/portals/cutefish.portal
%{_datadir}/xdg-desktop-portal/cutefish-portals.conf
%{_datadir}/dbus-1/services/org.freedesktop.impl.portal.desktop.cutefish.service
%{_prefix}/lib/systemd/user/xdg-desktop-portal-cutefish.service

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261220120440.00b5828-1
- Track upstream Cutefish nightly snapshot 00b5828

* Sun Dec 20 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Package pinned Cutefish XDG Desktop Portal backend for Fedora 45
- Run upstream D-Bus portal integration tests
