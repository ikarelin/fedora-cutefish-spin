Name:           cutefish-disk-utility
Version:        1.0+git20261221114139.130a2a8
Release:        1%{?dist}
Summary:        Disk and volume utility for the Cutefish desktop
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/disk-utility
Source0:        disk-utility-%{version}.tar.gz

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  dbus-daemon
BuildRequires:  glibc-langpack-en
BuildRequires:  cmake
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gettext
BuildRequires:  gtest-devel
BuildRequires:  rsms-inter-fonts
BuildRequires:  fontconfig
BuildRequires:  desktop-file-utils

Requires:       cutefish-toolkit%{?_isa}
Requires:       udisks2

%description
A graphical utility for inspecting and managing disks, partitions, volumes
and disk images in the Cutefish desktop. Disk operations are performed
through UDisks2 and its normal authorization policy.

%prep
%setup -q -n disk-utility
grep -F '130a2a8ef0c216615308adfc87f0f5a53c25986a' SOURCE-PINS.txt
grep -F 'find_package(CutefishToolkit REQUIRED)' CMakeLists.txt
grep -F 'add_subdirectory(tests)' CMakeLists.txt

%build
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DCMAKE_INSTALL_SYSCONFDIR=/etc \
    -DBUILD_TESTING=ON
cmake --build build --parallel 2
cat > build/cutefish-fontconfig.conf <<'FONTCONFIG'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "/etc/fonts/fonts.dtd">
<fontconfig>
  <include>/etc/fonts/fonts.conf</include>
  <match target="pattern">
    <test qual="any" name="family"><string>sans-serif</string></test>
    <edit name="family" mode="prepend" binding="strong"><string>Inter</string></edit>
  </match>
  <match target="font">
    <edit name="rgba" mode="assign"><const>rgb</const></edit>
    <edit name="antialias" mode="assign"><bool>true</bool></edit>
    <edit name="hintstyle" mode="assign"><const>hintfull</const></edit>
  </match>
</fontconfig>
FONTCONFIG
FONTCONFIG_FILE="$PWD/build/cutefish-fontconfig.conf" fc-match -f '%{family}\n' sans-serif | grep -F Inter
FONTCONFIG_FILE="$PWD/build/cutefish-fontconfig.conf" LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 QT_QPA_PLATFORM=offscreen dbus-run-session -- ctest --test-dir build --output-on-failure

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build
install -Dpm0644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE
%find_lang cutefish-disk-utility

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/cutefish-disk-utility.desktop
test -x %{buildroot}%{_bindir}/cutefish-disk-utility
test -s %{buildroot}%{_datadir}/applications/cutefish-disk-utility.desktop

%files -f cutefish-disk-utility.lang
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/cutefish-disk-utility
%{_datadir}/applications/cutefish-disk-utility.desktop

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261221114139.130a2a8-1
- Track upstream Cutefish nightly snapshot 130a2a8

* Sat Dec 26 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-3
- Declare dbus-daemon and glibc-langpack-en for the complete upstream test suite
- Match the accepted CI Inter-first Fontconfig setup for deterministic UI tests

* Sat Dec 26 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-2
- Declare dbus-daemon for dbus-run-session used by the full upstream CTest suite

* Sun Dec 20 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Package pinned Cutefish Disk Utility for Fedora 45
- Keep all upstream logic, scenario and layout tests enabled
- Use UDisks2 at runtime; filesystem helper utilities remain optional
