#!/bin/bash

# Install required packages
sudo pacman -Syu --noconfirm tk base-devel libx11 wget


wget https://www.python.org/ftp/python/3.12.7/Python-3.12.7.tgz
tar -xvzf Python-3.12.7.tgz
cd Python-3.12.7

# Configure and build with Tk support
./configure --enable-optimizations --with-tcltk-includes='-I/usr/include' --with-tcltk-libs='-L/usr/lib -ltcl8.6 -ltk8.6'
make -j$(nproc)
sudo make install
