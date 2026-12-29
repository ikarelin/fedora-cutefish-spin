Name:           cutefish-dm
Version:        1.0+git20261220124055.4e6adca
Release:        2%{?dist}
Summary:        Cutefish display manager and login greeter
License:        BSD-3-Clause
URL:            https://github.com/cutefishos/cutefish-dm
Source0:        cutefish-dm-%{version}.tar.gz
Source1:        cutefish-dm.sysusers
Source2:        cutefish-dm.tmpfiles
Source3:        cutefish_dm.te
Source4:        cutefish_dm.fc
Source5:        cutefish-session.target
Source6:        cutefish-session-shutdown.target
Source7:        LICENSE.fedora-patch
Patch0:         fedora-pam.patch

BuildRequires:  cutefish-toolkit-devel
BuildRequires:  cmake >= 3.22
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  pkgconf-pkg-config
BuildRequires:  gettext
BuildRequires:  pam-devel
BuildRequires:  gtest-devel
BuildRequires:  systemd-rpm-macros
BuildRequires:  selinux-policy
BuildRequires:  selinux-policy-devel

# Runtime dependencies for the SELinux module install/relabel scriptlets.
Requires:       selinux-policy >= 42.10
Requires:       selinux-policy-base >= 42.10
Requires:       libselinux-utils
Requires:       policycoreutils
Requires:       policycoreutils-python-utils

Requires:       cutefish-toolkit%{?_isa}
Requires:       cutefish-compositor
Requires:       pam
Requires:       systemd

%description
The Cutefish display manager, PAM login helper, Wayland login greeter
integration, and system service.

%prep
%autosetup -n dm -p1

%build
grep -F '4e6adca9208b4ee2a5136ce654fdf9b10a9259ae' SOURCE-PINS.txt
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_LIBDIR=%{_lib} \
    -DCMAKE_INSTALL_SYSCONFDIR=%{_sysconfdir} \
    -DBUILD_TESTING=ON
cmake --build build --parallel 2
ctest --test-dir build --output-on-failure

%install
rm -rf %{buildroot}
DESTDIR=%{buildroot} cmake --install build
install -Dpm0644 %{SOURCE1} %{buildroot}%{_prefix}/lib/sysusers.d/cutefish-dm.conf
install -Dpm0644 %{SOURCE2} %{buildroot}%{_prefix}/lib/tmpfiles.d/cutefish-dm.conf
install -Dpm0644 %{SOURCE5} %{buildroot}%{_prefix}/lib/systemd/user/cutefish-session.target
install -Dpm0644 %{SOURCE6} %{buildroot}%{_prefix}/lib/systemd/user/cutefish-session-shutdown.target

mkdir -p selinux
cp %{SOURCE3} selinux/cutefish_dm.te
cp %{SOURCE4} selinux/cutefish_dm.fc
make -f %{_datadir}/selinux/devel/Makefile -C selinux cutefish_dm.pp
install -Dpm0644 selinux/cutefish_dm.pp %{buildroot}%{_datadir}/selinux/packages/cutefish_dm.pp

%find_lang cutefish-dm --all-name

%files -f cutefish-dm.lang
%license LICENSE
%{_bindir}/cutefish-dm
%{_libexecdir}/cutefish-dm-helper
%{_libexecdir}/cutefish-dm-session
%{_prefix}/lib/systemd/system/cutefish-dm.service
%{_prefix}/lib/pam.d/cutefish-dm
%{_prefix}/lib/pam.d/cutefish-dm-greeter
%{_datadir}/dbus-1/system.d/org.cutefish.DisplayManager.conf
%{_prefix}/lib/systemd/user/pipewire.socket.d/cutefish-dm.conf
%{_prefix}/lib/systemd/user/pipewire.service.d/cutefish-dm.conf
%{_prefix}/lib/systemd/user/pipewire-pulse.socket.d/cutefish-dm.conf
%{_prefix}/lib/systemd/user/pipewire-pulse.service.d/cutefish-dm.conf
%{_prefix}/lib/systemd/user/wireplumber.service.d/cutefish-dm.conf
%{_prefix}/lib/systemd/user/filter-chain.service.d/cutefish-dm.conf
%{_prefix}/lib/sysusers.d/cutefish-dm.conf
%{_prefix}/lib/tmpfiles.d/cutefish-dm.conf
%{_prefix}/lib/systemd/user/cutefish-session.target
%{_prefix}/lib/systemd/user/cutefish-session-shutdown.target
%{_datadir}/selinux/packages/cutefish_dm.pp

%pre
%selinux_relabel_pre

%post
systemd-sysusers %{_prefix}/lib/sysusers.d/cutefish-dm.conf >/dev/null 2>&1 || :
systemd-tmpfiles --create %{_prefix}/lib/tmpfiles.d/cutefish-dm.conf >/dev/null 2>&1 || :
%selinux_modules_install %{_datadir}/selinux/packages/cutefish_dm.pp

%postun
if [ "$1" -eq 0 ]; then
    %selinux_modules_uninstall cutefish_dm
    %selinux_relabel_post
fi

%posttrans
%selinux_relabel_post

%changelog
* Tue Dec 29 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261220124055.4e6adca-2
- Make SELinux module removal and file-context restoration explicitly final-erase-only
- Align PAM SELinux session ordering with Fedora login stack

* Mon Dec 28 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0+git20261220124055.4e6adca-1
- Track upstream Cutefish nightly snapshot 4e6adca

* Sat Dec 26 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-4
- Import Cutefish desktop identity into the user manager and manage graphical-session.target for XDG portal activation

* Sat Dec 26 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-3
- Order Cutefish DM after and conflict with GDM to prevent concurrent display managers

* Sat Dec 26 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-2
- Add Fedora SELinux integration using the existing xdm_t domain

* Sat Dec 19 2026 Fedora Cutefish Project <noreply@example.invalid> - 1.0-1
- Package pinned Cutefish display manager for Fedora 45
- Adapt PAM stacks and locale handling to Fedora
