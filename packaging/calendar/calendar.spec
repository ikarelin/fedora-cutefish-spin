Name:           cutefish-calendar
Version:        1.0+git20261222143302.8a61133
Release:        1%{?dist}
Summary:        Calendar application for the Cutefish desktop
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/calendar
Source0:        calendar-%{version}.tar.gz

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  cmake
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gettext
BuildRequires:  libical-devel
BuildRequires:  libicu-devel
BuildRequires:  libcurl-devel
BuildRequires:  gtest-devel
BuildRequires:  dbus-daemon
BuildRequires:  dbus-tools
BuildRequires:  desktop-file-utils

Requires:       cutefish-toolkit%{?_isa}

%description
Cutefish Calendar manages local and subscribed iCalendar calendars, recurring
events, reminders, and day, week, month and year views.

%prep
%setup -q -n calendar
grep -F '8a61133b670160ec7247908455305533ff6d268a' SOURCE-PINS.txt
# Mark the project-specific desktop environment identifier as an extension.
sed -i 's/^OnlyShowIn=Cutefish;$/OnlyShowIn=X-Cutefish;/' cutefish-calendar-reminders.desktop
grep -F 'OnlyShowIn=X-Cutefish;' cutefish-calendar-reminders.desktop

%build
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DCMAKE_INSTALL_SYSCONFDIR=%{_sysconfdir} \
    -DBUILD_TESTING=ON
cmake --build build --parallel 2
dbus-run-session -- ctest --test-dir build --output-on-failure

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build
install -Dpm0644 LICENSE %{buildroot}%{_licensedir}/%{name}/LICENSE

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/cutefish-calendar.desktop
desktop-file-validate %{buildroot}%{_sysconfdir}/xdg/autostart/cutefish-calendar-reminders.desktop
test -x %{buildroot}%{_bindir}/cutefish-calendar
test -x %{buildroot}%{_bindir}/cutefish-calendar-reminders

%files
%license %{_licensedir}/%{name}/LICENSE
%{_bindir}/cutefish-calendar
%{_bindir}/cutefish-calendar-reminders
%{_datadir}/applications/cutefish-calendar.desktop
%{_sysconfdir}/xdg/autostart/cutefish-calendar-reminders.desktop
%{_datadir}/locale/*/LC_MESSAGES/cutefish-calendar.mo

%changelog
* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261222143302.8a61133-1
- Track upstream Cutefish nightly snapshot 8a61133

* Sun Dec 20 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-2
- Use a specification-compliant vendor-prefixed desktop environment identifier for the reminder autostart entry
- Package pinned Cutefish Calendar for Fedora 45
- Build logic, scenario and headless layout test suites under a D-Bus session
- Install the session reminder autostart entry under /etc/xdg/autostart
