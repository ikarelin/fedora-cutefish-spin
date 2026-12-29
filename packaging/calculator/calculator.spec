Name:           cutefish-calculator
Version:        1.0+git20261217075028.64108a8
Release:        1%{?dist}
Summary:        Calculator application for the Cutefish desktop
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/calculator
Source0:        calculator-%{version}.tar.gz

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  cmake
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gettext
BuildRequires:  gtest-devel
BuildRequires:  desktop-file-utils
BuildRequires:  fontconfig
BuildRequires:  rsms-inter-fonts

Requires:       cutefish-toolkit%{?_isa}

%description
A simple calculator for the Cutefish desktop, with keyboard input and a
history of recent calculations.

%prep
%setup -q -n calculator
grep -F '64108a808b11a234a04659680d50d75433e0e6fc' SOURCE-PINS.txt

%build
rpm -q rsms-inter-fonts
fc-cache -f
fc-list : family | grep -E '(^|,)Inter(,|$)'
fc-match Inter | grep -qi Inter
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DBUILD_TESTING=ON
cmake --build build --parallel 2
QT_QPA_PLATFORM=offscreen ctest --test-dir build --output-on-failure

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build
install -Dpm0644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/cutefish-calculator.desktop
test -x %{buildroot}%{_bindir}/cutefish-calculator

%files
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/cutefish-calculator
%{_datadir}/applications/cutefish-calculator.desktop
%{_datadir}/locale/*/LC_MESSAGES/cutefish-calculator.mo

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261217075028.64108a8-1
- Track upstream Cutefish nightly snapshot 64108a8

* Sun Dec 20 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Package pinned Cutefish Calculator for Fedora 45
- Keep upstream logic, scenario and headless layout tests enabled
