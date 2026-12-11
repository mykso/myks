{
  description = "Configuration framework for Kubernetes applications";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs [
          "aarch64-darwin"
          "aarch64-linux"
          "x86_64-darwin"
          "x86_64-linux"
        ] (system: f nixpkgs.legacyPackages.${system});
      baseVersion = builtins.readFile ./version.txt;
      commit = self.shortRev or self.dirtyShortRev or "unknown";
    in
    {
      packages = forAllSystems (pkgs: rec {
        default = myks;
        # CI's autofix job runs it to refresh vendorHash.
        inherit (pkgs) nix-update;
        myks = pkgs.buildGoModule {
          pname = "myks";
          version = "${baseVersion}-${commit}";
          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              ./go.mod
              ./go.sum
              ./cmd
              ./internal
              ./main.go
            ];
          };
          vendorHash = "sha256-QPGk7MGz1DplcWCIISvjFdC+qCwPR6AC9qeq+TT7o4A=";

          env.CGO_ENABLED = 0;
          # The tests need helm and the myks binary on PATH; CI runs them.
          doCheck = false;
          ldflags = [
            "-s"
            "-w"
            "-X=main.version=${baseVersion}"
            "-X=main.commit=${commit}"
            "-X=main.date=1970-01-01"
          ];

          meta = {
            changelog = "https://github.com/mykso/myks/blob/${baseVersion}/CHANGELOG.md";
            description = "Configuration framework for Kubernetes applications";
            homepage = "https://github.com/mykso/myks";
            license = pkgs.lib.licenses.mit;
            mainProgram = "myks";
          };
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            go
            golangci-lint
            goreleaser
            kubernetes-helm
            nodejs
          ];
          # The tests run the embedded tools through the myks binary found on PATH.
          shellHook = ''
            export PATH="$PWD/bin:$PATH"
          '';
        };
      });
    };
}
