#!/bin/bash

EXIFTOOL_VERSION="13.59"

echo 'Updating packages...'
sudo dnf update -y > /dev/null 2>&1

echo 'Upgrading system...'
sudo dnf upgrade -y > /dev/null 2>&1

echo 'Installing base packages...'
sudo dnf install -y texlive ghostscript texlive-dvisvgm poppler-utils unzip ImageMagick aspell graphviz git python3 python3-pip telnet > /dev/null 2>&1

echo 'Installing exiftool...'
# Downloaded from GitHub because it keeps all the versions. SourceForge removes the old ones when a new one is released.
exiftool_dir=$(mktemp -d)
if curl -fsSL --retry 3 "https://github.com/exiftool/exiftool/archive/refs/tags/${EXIFTOOL_VERSION}.tar.gz" |
    tar -xz -C "$exiftool_dir" --strip-components=1 &&
    (cd "$exiftool_dir" && perl Makefile.PL > /dev/null && sudo make install > /dev/null); then
    echo "exiftool $EXIFTOOL_VERSION installed."
else
    # Do not exit, because the following steps do not depend on exiftool.
    echo "ERROR: exiftool $EXIFTOOL_VERSION could not be installed"
fi
sudo rm -rf "$exiftool_dir"

echo 'Setting locale...'
sudo localectl set-locale LANG=ca_ES.utf8

echo 'Setting system timezone...'
sudo timedatectl set-timezone Europe/Madrid

echo 'Setting log permissions...'
sudo chmod -R 777 /var/log

echo 'Setting swapsize...'
# Size of swapfile in megabytes
swapsize=2000

# Does the swap file already exist?
grep -q "swapfile" /etc/fstab

# If not, then create it
if [ $? -ne 0 ]; then
  echo 'swapfile not found. Adding swapfile...'
  fallocate -l ${swapsize}M /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap defaults 0 0' >> /etc/fstab
else
  echo 'swapfile found. No changes made.'
fi
