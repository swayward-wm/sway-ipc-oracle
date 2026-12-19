{
  description = "Reproducible harness environment for sway-ipc-oracle sweeps";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      mkOracleEnv =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          # Match Containerfile (google-noto-sans-mono-vf-fonts): pin monospace
          # exclusively to Noto Sans Mono so Pango titlebar metrics match the
          # reference sway 1.12 capture across hosts instead of drifting with
          # system fontconfig.
          fontsConf = pkgs.writeText "oracle-fonts.conf" ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
            <fontconfig>
              <dir>${pkgs.noto-fonts}/share/fonts</dir>
              <cachedir>/tmp/sway-ipc-oracle-fontconfig-cache</cachedir>
              <alias>
                <family>monospace</family>
                <prefer><family>Noto Sans Mono</family></prefer>
              </alias>
            </fontconfig>
          '';
          pkgConfigPath =
            pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" [
              pkgs.wayland
              pkgs.wayland-protocols
            ]
            + ":"
            + pkgs.lib.makeSearchPath "share/pkgconfig" [
              pkgs.wayland-protocols
            ];
        in
        {
          inherit pkgs fontsConf pkgConfigPath;
        };
    in
    {
      devShells = forAllSystems (
        system:
        let
          inherit (mkOracleEnv system) pkgs fontsConf pkgConfigPath;
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.python3
              pkgs.foot
              pkgs.pkg-config
              pkgs.wayland-scanner
              pkgs.wayland
              pkgs.wayland-protocols
              pkgs.fontconfig
            ];

            FONTCONFIG_FILE = fontsConf;
            PKG_CONFIG_PATH = pkgConfigPath;
          };
        }
      );

      apps = forAllSystems (
        system:
        let
          inherit (mkOracleEnv system) pkgs fontsConf pkgConfigPath;
          runtimePath = pkgs.lib.makeBinPath [
            pkgs.bash
            pkgs.coreutils
            pkgs.findutils
            pkgs.gawk
            pkgs.git
            pkgs.gnused
            pkgs.util-linux
            pkgs.python3
            pkgs.foot
            pkgs.pkg-config
            pkgs.wayland-scanner
            pkgs.stdenv.cc
          ];
          sweepWrapper = pkgs.writeShellScriptBin "oracle-sweep" ''
            set -euo pipefail
            export FONTCONFIG_FILE="${fontsConf}"
            export PKG_CONFIG_PATH="${pkgConfigPath}"
            export PATH="${runtimePath}:$PATH"

            usage() {
              echo "Usage: nix run <oracle-flake>#oracle-sweep -- [--reuse] <oracle-worktree> <out-dir> <swayward-checkout>" >&2
              exit 2
            }

            args=("$@")
            pos=()
            for a in "$@"; do
              case "$a" in
                --reuse) ;;
                -h|--help) usage ;;
                *) pos+=("$a") ;;
              esac
            done
            [ "''${#pos[@]}" -ge 3 ] || usage
            swayward_dir="''${pos[2]}"
            exec bash "$swayward_dir/contrib/oracle-sweep" "''${args[@]}"
          '';
        in
        {
          oracle-sweep = {
            type = "app";
            program = "${sweepWrapper}/bin/oracle-sweep";
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
