{
  description = "FAPID AArch64 assembly file encryption utility, for testing arm assembly";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in {
          fapid = pkgs.stdenv.mkDerivation {
            pname = "fapid";
            version = "1.0.0";
            src = ./.;
            nativeBuildInputs = [ pkgs.clang pkgs.lld pkgs.just ];
            buildInputs = [ pkgs.libsodium pkgs.zstd ];
            dontStrip = true;
            buildPhase = ''
              mkdir -p build
              i=0
              test_objs=""
              for f in $(find src -name '*.asm' -print | sort); do
                clang -c "$f" -o "build/obj-$i.o"
                if [ "$f" != "src/main.asm" ]; then
                  test_objs="$test_objs build/obj-$i.o"
                fi
                i=$((i + 1))
              done
              clang build/obj-*.o \
                -L${pkgs.libsodium}/lib -lsodium \
                -L${pkgs.zstd.dev}/lib -lzstd \
                -o fapid
              for f in $(find tests -name '*.asm' -print | sort); do
                name=$(basename "$f" .asm)
                clang -c "$f" -o "build/test-$name.o"
                clang "build/test-$name.o" $test_objs \
                  -L${pkgs.libsodium}/lib -lsodium \
                  -L${pkgs.zstd.dev}/lib -lzstd \
                  -o "test-$name"
              done
            '';
            installPhase = ''
              mkdir -p $out/bin
              install -m 0755 fapid $out/bin/fapid
              for f in test-*; do
                install -m 0755 "$f" "$out/bin/$f"
              done
            '';
            doCheck = false;
          };
          default = self.packages.${system}.fapid;
        });

      devShells = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          default = pkgs.mkShell {
            nativeBuildInputs = [ pkgs.clang pkgs.lld pkgs.just pkgs.nix ];
            buildInputs = [ pkgs.libsodium pkgs.zstd pkgs.libarchive ];
          };
        });

      checks = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          test = self.packages.${system}.fapid;
        });
    };
}
