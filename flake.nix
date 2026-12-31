{
  description = "Homelab's patched builds of upstream packages";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Comin and System Manager build against homelab's stable release.
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    comin = {
      url = "github:nlewo/comin/fdc631cb98a9416440f9571205e1a3ce70178c4b";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    system-manager = {
      url = "github:numtide/system-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    # Consumers take the module from this input too, so it matches the program built here.
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-stable, comin, system-manager, sops-nix }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      netdataPkgs = import nixpkgs-stable {
        system = "x86_64-linux";
        config.allowUnfreePredicate = package: nixpkgs-stable.lib.getName package == "netdata";
      };
      cominFor = system: import ./pkgs/comin comin.packages.${system}.default;
      # Official release binaries, downloaded rather than built.
      giteaRunnerFor = system: nixpkgs-stable.legacyPackages.${system}.callPackage ./pkgs/gitea-runner { };
      openbaoPluginFor = system:
        nixpkgs-stable.legacyPackages.${system}.callPackage ./pkgs/openbao-plugin-secrets-github { };
      systemManagerFor = system:
        (import nixpkgs-stable { inherit system; overlays = [ (import ./pkgs/system-manager) ]; }).callPackage
          "${system-manager}/package.nix" { };
      userbornFor = system:
        (import "${system-manager.inputs.userborn}/nix/packages" {
          pkgs = nixpkgs-stable.legacyPackages.${system};
        }).userborn;
      sopsInstallSecretsFor = system:
        (import sops-nix { pkgs = nixpkgs-stable.legacyPackages.${system}; }).sops-install-secrets;
    in
    {
      # System Manager's library builds its own package. This overlay hands it the one built here,
      # so a consumer on another nixpkgs revision still downloads it.
      overlays.system-manager = _final: prev: {
        rustPlatform = prev.rustPlatform // {
          buildRustPackage = args:
            let package = prev.rustPlatform.buildRustPackage args;
            in if (package.pname or null) == "system-manager"
            then self.packages.${prev.stdenv.hostPlatform.system}.system-manager
            else package;
        };
      };

      packages.x86_64-linux = {
        atlantis = pkgs.callPackage ./pkgs/atlantis { };
        comin = cominFor "x86_64-linux";
        system-manager = systemManagerFor "x86_64-linux";
        userborn = userbornFor "x86_64-linux";
        sops-install-secrets = sopsInstallSecretsFor "x86_64-linux";
        gitea-runner = giteaRunnerFor "x86_64-linux";
        openbao-plugin-secrets-github = openbaoPluginFor "x86_64-linux";
        netdata = netdataPkgs.netdataCloud;
      };
      packages.aarch64-linux = {
        comin = cominFor "aarch64-linux";
        sops-install-secrets = sopsInstallSecretsFor "aarch64-linux";
        gitea-runner = giteaRunnerFor "aarch64-linux";
        openbao-plugin-secrets-github = openbaoPluginFor "aarch64-linux";
      };

      # gitea.com refuses GitHub-hosted runners, so the Gitea runner's download
      # is only evaluated here; homelab's machines fetch it.
      checks = builtins.mapAttrs (
        system: packages:
        removeAttrs packages [ "gitea-runner" ]
        // {
          # Run alone, the plugin only says what it is, which still proves this architecture's release starts.
          openbao-plugin-starts = nixpkgs-stable.legacyPackages.${system}.runCommand "openbao-plugin-starts" { } ''
            (${packages.openbao-plugin-secrets-github}/bin/openbao-plugin-secrets-github 2>&1 || true) \
              | grep -F "This binary is a plugin" > "$out"
          '';
        }
        // nixpkgs-stable.lib.optionalAttrs (system == "x86_64-linux") {
          netdata-license = netdataPkgs.runCommand "netdata-dashboard-license" { } ''
            dashboard=${packages.netdata}/share/netdata/web/v3
            grep -Fq 'Netdata Cloud UI License v1.0 (NCUL1)' "$dashboard/LICENSE.md"
            test -s "$dashboard/3D_PARTY_LICENSES.txt"
            touch "$out"
          '';
        }
      ) self.packages;
    };
}
