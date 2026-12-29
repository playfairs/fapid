set shell := ["bash", "-cu"]

build:
    nix build .#fapid

release:
    nix build .#fapid --option substitute true

debug:
    nix build .#fapid --print-build-logs

test:
    nix build .#fapid --print-build-logs
    for f in result/bin/test-*; do "$f" || exit 1; done

clean:
    rm -rf result build

install:
    nix profile install .#fapid

uninstall:
    nix profile remove fapid

check:
    nix flake check --all-systems

format:
    clang-format -i $(find src tests include -name '*.asm')

help:
    @just --list
