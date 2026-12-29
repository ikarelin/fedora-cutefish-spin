Name:           cutefish-clock
Version:        1.0+git20261221125852.1c19161
Release:        1%{?dist}
Summary:        Clock application for the Cutefish desktop
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/clock
Source0:        clock-%{version}.tar.gz

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  cmake
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gettext
BuildRequires:  gtest-devel
BuildRequires:  desktop-file-utils
BuildRequires:  dbus-daemon
BuildRequires:  glibc-langpack-en
BuildRequires:  libicu-devel
BuildRequires:  pipewire-devel

Requires:       cutefish-toolkit%{?_isa}
Requires:       pipewire-libs%{?_isa}

%description
World clocks, alarms, a stopwatch and timers for the Cutefish desktop.
Alarms and timers continue through a session D-Bus service while the main
window is closed.

%prep
%setup -q -n clock
grep -F '1c19161b022875a6d1029b365e934e8fd3245286' SOURCE-PINS.txt
grep -F 'OnlyShowIn=X-Cutefish;' src/service/cutefish-clock-alarms.desktop

%build
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DCMAKE_INSTALL_SYSCONFDIR=/etc \
    -DBUILD_TESTING=ON
cmake --build build --parallel 2
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 dbus-run-session -- env QT_QPA_PLATFORM=offscreen ctest --test-dir build --output-on-failure

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build
install -Dpm0644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE
install -Dpm0644 LICENSE.fedora-patches %{buildroot}%{_licensedir}/%{name}/LICENSE.fedora-patches

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/cutefish-clock.desktop
desktop-file-validate %{buildroot}/etc/xdg/autostart/cutefish-clock-alarms.desktop
test -x %{buildroot}%{_bindir}/cutefish-clock
test -x %{buildroot}%{_bindir}/cutefish-clock-alarms
test -s %{buildroot}%{_datadir}/dbus-1/services/org.cutefish.Clock.service
test -s %{buildroot}%{_datadir}/dbus-1/services/org.cutefish.ClockAlarms.service

%files
%license %{_licensedir}/%{name}/LICENSE
%license %{_licensedir}/%{name}/LICENSE.fedora-patches
%{_bindir}/cutefish-clock
%{_bindir}/cutefish-clock-alarms
%{_datadir}/applications/cutefish-clock.desktop
%{_datadir}/dbus-1/services/org.cutefish.Clock.service
%{_datadir}/dbus-1/services/org.cutefish.ClockAlarms.service
%config(noreplace) /etc/xdg/autostart/cutefish-clock-alarms.desktop
%{_datadir}/locale/*/LC_MESSAGES/cutefish-clock.mo

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261221125852.1c19161-1
- Track upstream Cutefish nightly snapshot 1c19161

* Sat Dec 26 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-2
- Set en_US.UTF-8 explicitly for locale-dependent upstream tests in Mock and CI

* Sun Dec 20 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Package pinned Cutefish Clock for Fedora 45
- Keep all upstream logic, scenario, layout and translation-fit tests enabled
