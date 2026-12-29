Name:           cutefish-qt-plugins
Version:        1.0+git20261210154534.cd204c6
Release:        1%{?dist}
Summary:        Qt platform theme, scrolling and image format plugins for Cutefish
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/qt-plugins
Source0:        cutefish-qt-plugins-%{version}.tar.gz

BuildRequires:  cmake >= 3.16
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  dbus-daemon
BuildRequires:  qt6-qtbase-devel
BuildRequires:  qt6-qtbase-private-devel
BuildRequires:  qt6-qtdeclarative-devel
BuildRequires:  wayland-devel
BuildRequires:  wayland-protocols-devel
BuildRequires:  librsvg2-devel
BuildRequires:  libheif-devel
BuildRequires:  libjxl-devel

Requires:       qt6-qtbase
Requires:       qt6-qtdeclarative
Requires:       librsvg2
Requires:       libheif
Requires:       libjxl

%description
Cutefish Qt plugins integrate Qt applications with the Cutefish desktop.
They provide the Cutefish platform theme and file chooser, consistent
touchpad scrolling, and SVG, HEIF/HEIC/AVIF and JPEG XL image format support.

%prep
%setup -q -n qt-plugins
grep -F 'cd204c6691456d5badbf57ffe03d4f03e7f368cd' SOURCE-PINS.txt

%build
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DBUILD_TESTING=ON
cmake --build build --parallel 2

%check
dbus-run-session -- ctest --test-dir build --output-on-failure

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build

%files
%license LICENSE
%{_libdir}/libcutefish-qt-scrolling.so
%{_libdir}/libcutefish-qt-scrolling-quick.so
%{_libdir}/libcutefish-qt-scrolling-widgets.so
%{_libdir}/qt6/plugins/platformthemes/libcutefishplatformtheme.so
%{_libdir}/qt6/plugins/imageformats/libqsvg-rsvg.so
%{_libdir}/qt6/plugins/imageformats/libqheif.so
%{_libdir}/qt6/plugins/imageformats/libqjxl.so

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261210154534.cd204c6-1
- Track upstream Cutefish nightly snapshot cd204c6

* Sat Dec 19 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Build pinned Cutefish Qt plugins against Fedora Qt 6
- Package platform theme, scrolling libraries and image format plugins
- Run upstream CTest suite during RPM build
