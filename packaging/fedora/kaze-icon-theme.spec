# Build from the top of the repo:
#   rpmbuild -bb --define "kaze_version 2026.12.26" --define "kaze_source $PWD" packaging/fedora/kaze-icon-theme.spec

Name:           kaze-icon-theme
Version:        %{kaze_version}
Release:        1
Summary:        Refresh of the KDE Breeze icons
License:        GPL-3.0-only
URL:            https://github.com/2O48/Kaze
BuildArch:      noarch
Requires:       hicolor-icon-theme
Recommends:     breeze-icon-theme

%description
Kaze is an unofficial refresh of KDE's Breeze icons. It comes in dark, light
and twilight variants.

%prep
cp %{kaze_source}/LICENSE .

%install
install -d %{buildroot}%{_datadir}/icons
cp -RP %{kaze_source}/Kaze-{dark,light,twilight}{,-sidebar} %{buildroot}%{_datadir}/icons/
chmod -R u=rwX,go=rX %{buildroot}%{_datadir}/icons
touch %{buildroot}%{_datadir}/icons/Kaze-{dark,light,twilight}{,-sidebar}/icon-theme.cache

%files
%license LICENSE
%{_datadir}/icons/Kaze-dark/
%{_datadir}/icons/Kaze-light/
%{_datadir}/icons/Kaze-twilight/
%{_datadir}/icons/Kaze-dark-sidebar/
%{_datadir}/icons/Kaze-light-sidebar/
%{_datadir}/icons/Kaze-twilight-sidebar/
%ghost %{_datadir}/icons/Kaze-dark/icon-theme.cache
%ghost %{_datadir}/icons/Kaze-light/icon-theme.cache
%ghost %{_datadir}/icons/Kaze-twilight/icon-theme.cache
%ghost %{_datadir}/icons/Kaze-dark-sidebar/icon-theme.cache
%ghost %{_datadir}/icons/Kaze-light-sidebar/icon-theme.cache
%ghost %{_datadir}/icons/Kaze-twilight-sidebar/icon-theme.cache
