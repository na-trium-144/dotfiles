#!/usr/bin/env bash
set -e
unset CC
unset CXX
unset flags
shopt -s expand_aliases
source $_chezmoi_root/scripts/brew_local_aliases.sh

if [[ ${_uname} = MINGW64_NT ]]; then
    # for doxygen
    type flex || pacman -S --noconfirm flex
    type bison || pacman -S --noconfirm bison
elif type brew; then
    brew install bison m4 cmake
    brew-activate || true
    export PATH="$(brew --prefix bison)/bin:$(brew --prefix m4)/bin:$PATH"
elif type apt-get; then
    type sudo && sudo=sudo
    $sudo apt-get install -y build-essential cmake flex bison git
    if ! type python3; then
        $sudo apt-get install -y python3
    fi
fi
mkdir -p $(dirname $0)/workdir
pushd $(dirname $0)/workdir
if [[ ! -d doxygen ]]; then
    git clone --depth 1 -b Release_1_9_7 https://github.com/doxygen/doxygen.git
fi
cd doxygen
cmake -Bbuild -DCMAKE_INSTALL_PREFIX=$HOME/.local -DCMAKE_POLICY_VERSION_MINIMUM=3.5 $flags
cmake --build build --target install -j$(nproc)
popd
