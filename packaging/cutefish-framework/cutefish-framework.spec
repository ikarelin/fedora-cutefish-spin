Name:           cutefish-framework
Version:        1.0+git20261227180457.60d51bc
Release:        3%{?dist}
Summary:        Shared system APIs for the Cutefish desktop
License:        BSD-3-Clause AND Apache-2.0 AND MIT AND BSL-1.0 AND FTL AND LicenseRef-AGG-2.3 AND LicenseRef-Matt-McCutchen-Public-Domain
URL:            https://github.com/cutefishos/cutefish-framework
Source0:        cutefish-framework-%{version}.tar.gz

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  cmake >= 3.16
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gettext
BuildRequires:  pipewire-devel
BuildRequires:  fontconfig-devel
BuildRequires:  freetype-devel
BuildRequires:  harfbuzz-devel
BuildRequires:  lcms2-devel
BuildRequires:  openjpeg2-devel
BuildRequires:  libjpeg-turbo-devel
BuildRequires:  zlib-devel
BuildRequires:  libpng-devel
BuildRequires:  libicu-devel
BuildRequires:  highway-devel
BuildRequires:  abseil-cpp-devel

Requires:       cutefish-toolkit%{?_isa}

%description
Shared system API libraries for Cutefish components and applications,
including service clients, file operations and PDF document support.

%package devel
Summary:        Development files for cutefish-framework
Requires:       %{name}%{?_isa} = %{version}-%{release}
Requires:       cutefish-toolkit-devel%{?_isa}
Requires:       pipewire-devel

%description devel
Public headers, CMake package metadata and linker symlinks for applications
that build against cutefish-framework.

%prep
%setup -q -n framework
grep -F 'Framework commit: 60d51bc5b8f078bdf02e86c9161fa7ba614c00c4' SOURCE-PINS.txt
grep -F 'PDFium revision: 99da130a26ad610843d041a509efd8ea68cc05b7' SOURCE-PINS.txt
grep -F 'Chromium build revision: 0c62137b8623a3fab2c6aa5d7c94f719b3aa31f6' SOURCE-PINS.txt
grep -F 'Dragonbox revision: beeeef91cf6fef89a4d4ba5e95d47ca64ccb3a44' SOURCE-PINS.txt
grep -F 'fast_float revision: 42f254836ee416ffcf2f4e6576260003ac33d48c' SOURCE-PINS.txt

%build
# PDFium, Chromium build headers, Dragonbox and fast_float are bundled in
# Source0. Never run scripts/fetch-pdfium.sh from %build.
test -s third_party/pdfium/public/fpdfview.h
test -s third_party/pdfium-deps/build/build_config.h
test -s LICENSES/pdfium-BSD-3-Clause.txt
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
for license_file in LICENSES/*; do
    install -Dpm0644 "$license_file" \
        "%{buildroot}%{_licensedir}/%{name}/third-party/$(basename "$license_file")"
done

%{?ldconfig_scriptlets}

%files
%license %{_licensedir}/%{name}/LICENSE
%license %{_licensedir}/%{name}/third-party/*
%{_libdir}/libcutefish-*-client.so.1*
%{_libdir}/libcutefish-files.so.1*
%{_libdir}/libcutefish-files-thumbnails.so.1*
%{_libdir}/libcutefish-pdf.so.1*
%{_libexecdir}/cutefish-pdf-thumbnailer
%{_datadir}/thumbnailers/cutefish-pdf.thumbnailer
%{_datadir}/locale/*/LC_MESSAGES/cutefish-framework.mo

%files devel
%{_includedir}/cutefish/
%{_libdir}/libcutefish-*-client.so
%{_libdir}/libcutefish-files.so
%{_libdir}/libcutefish-files-thumbnails.so
%{_libdir}/libcutefish-pdf.so
%{_libdir}/cmake/CutefishClients/
%{_libdir}/cmake/CutefishFiles/
%{_libdir}/cmake/CutefishPdf/

%changelog
* Sat Jan 02 2027 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261227180457.60d51bc-3
- Preserve the bundled FreeType FTL notice and declare the complete bundled license set
- Harden source preparation cleanup to a fixed repository-owned work directory

* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261227180457.60d51bc-2
- Package the PDF thumbnailer executable and its shared-mime thumbnailer registration

* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261227180457.60d51bc-1
- Track upstream Cutefish nightly snapshot 60d51bc

* Fri Dec 25 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-2
- Require PipeWire development headers from the Framework devel subpackage

* Sat Dec 19 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Build pinned Cutefish Framework and bundled PDFium from an offline source archive
- Split runtime libraries and development files
- Preserve upstream and bundled third-party license notices
