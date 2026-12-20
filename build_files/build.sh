#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# Create a dummy mozilla-openh264 package so Firefox never fails on Cisco repo sync delays
dnf5 install -y rpm-build
mkdir -p /tmp/dummy-openh264
cat << 'EOF' > /tmp/dummy-openh264/mozilla-openh264.spec
Name:           mozilla-openh264
Version:        2.6.0
Release:        1%{?dist}
Summary:        Dummy package to satisfy Firefox dependency on Bazzite
License:        MIT
Provides:       mozilla-openh264 = %{version}-%{release}

%description
Dummy package to prevent Cisco repository sync issues when installing native Firefox.

%files
EOF

rpmbuild -bb --define "_topdir /tmp/dummy-openh264" --define "_rpmdir /tmp/dummy-openh264" /tmp/dummy-openh264/mozilla-openh264.spec

dnf5 install -y /tmp/dummy-openh264/x86_64/mozilla-openh264-*.rpm
rm -rf /tmp/dummy-openh264
dnf5 remove -y rpm-build

dnf5 -y copr enable lizardbyte/stable 

dnf5 install -y pcsc-cyberjack AusweisApp2 firefox thunderbird keepassxc sunshine konqueror

dnf5 -y copr disable lizardbyte/stable 

dnf5 config-manager addrepo --set=baseurl="https://packages.microsoft.com/yumrepos/vscode" --id="vscode"
dnf5 config-manager setopt vscode.enabled=0
# FIXME: gpgcheck is broken for vscode due to it using `asc` for checking
# seems to be broken on newer rpm security policies.
dnf5 config-manager setopt vscode.gpgcheck=0
dnf5 install --nogpgcheck --enable-repo="vscode" -y \
    code

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

# systemctl enable podman.socket
