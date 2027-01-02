Name:           cutefish-toolkit
Version:        1.0+git20261227104552.6c8e76b
Release:        2%{?dist}
Summary:        Cutefish UI toolkit libraries
Requires:       shared-mime-info
License:        BSD-3-Clause AND Apache-2.0
URL:            https://github.com/cutefishos/cutefish-toolkit
Source0:        cutefish-toolkit-%{version}.tar.gz

BuildRequires:  cmake >= 3.22
BuildRequires:  ninja-build
BuildRequires:  clang
BuildRequires:  gcc-c++
BuildRequires:  python3
BuildRequires:  pkgconf-pkg-config
BuildRequires:  wayland-devel
BuildRequires:  wayland-protocols-devel
BuildRequires:  mesa-libEGL-devel
BuildRequires:  mesa-libGLES-devel
BuildRequires:  libxkbcommon-devel
BuildRequires:  systemd-devel
BuildRequires:  fontconfig-devel
BuildRequires:  freetype-devel
BuildRequires:  harfbuzz-devel
BuildRequires:  libicu-devel
BuildRequires:  libpng-devel
BuildRequires:  libjpeg-turbo-devel
BuildRequires:  zlib-devel
BuildRequires:  expat-devel
BuildRequires:  libwebp-devel
BuildRequires:  libtiff-devel
BuildRequires:  libheif-devel
BuildRequires:  libjxl-devel
BuildRequires:  libatomic

%description
Shared UI toolkit libraries and translations used by the Cutefish desktop
environment. The source archive includes the pinned upstream Toolkit and
Skia sources together with the GN build tool required by Skia.

%package devel
Summary:        Development files for cutefish-toolkit
Requires:       %{name}%{?_isa} = %{version}-%{release}

%description devel
Headers, CMake package metadata and linker symlinks for applications that
build against cutefish-toolkit.

%prep
%setup -q -n toolkit
grep -F 'Toolkit commit: 6c8e76b97a6916f22db1ad47e849cb8795d8ec56' SOURCE-PINS.txt
grep -F 'Skia commit: 9512aca3e71f1f5b9d8148e3936b43e7213d3c91' SOURCE-PINS.txt
grep -F 'GN CIPD git revision: b2afae122eeb6ce09c52d63f67dc53fc517dbdc8' SOURCE-PINS.txt

%build
# All inputs are in Source0. The build intentionally does not run the upstream
# fetch-skia.sh helper and must succeed with networking disabled.
test -x third_party/skia/bin/gn
test -f third_party/skia/BUILD.gn
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DBUILD_TESTING=OFF
cmake --build build --parallel 2

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build
install -Dpm0644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE
install -Dpm0644 third_party/skia/LICENSE %{buildroot}%{_licensedir}/%{name}/SKIA-LICENSE
install -Dpm0644 third_party/skia/modules/skcms/LICENSE %{buildroot}%{_licensedir}/%{name}/SKCMS-LICENSE
install -Dpm0644 third_party/skia/third_party/expat/LICENSE %{buildroot}%{_licensedir}/%{name}/EXPAT-LICENSE
install -Dpm0644 LICENSE.fedora-patch %{buildroot}%{_licensedir}/%{name}/LICENSE.fedora-patch

%{?ldconfig_scriptlets}

%files
%license %{_licensedir}/%{name}/LICENSE
%license %{_licensedir}/%{name}/SKIA-LICENSE
%license %{_licensedir}/%{name}/SKCMS-LICENSE
%license %{_licensedir}/%{name}/EXPAT-LICENSE
%license %{_licensedir}/%{name}/LICENSE.fedora-patch
%{_libdir}/libcutefish-toolkit-base.so.1*
%{_libdir}/libcutefish-toolkit.so.1*
%{_datadir}/locale/*/LC_MESSAGES/cutefish-toolkit.mo

%files devel
%{_includedir}/cutefish-toolkit/
%{_includedir}/cutefish-toolkit-base/
%{_libdir}/libcutefish-toolkit-base.so
%{_libdir}/libcutefish-toolkit.so
%{_libdir}/cmake/CutefishToolkit/

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261227104552.6c8e76b-1
- Track upstream Cutefish nightly snapshot 6c8e76b
- Pin and verify the GN executable by SHA-256
- Apply the positioned-glyph patch with zero fuzz
- Include all applicable runtime license notices and source provenance
- Harden source preparation cleanup

* Fri Dec 25 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-4
- Require shared-mime-info for the runtime MIME database

* Mon Dec 21 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-3
- Add positioned-glyph Skia rasterization API for COLRv1 color fonts

* Sat Dec 19 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-2
- Build Toolkit and bundled Skia from the complete offline source archive
- Add build dependencies and produce a source-complete SRPM
