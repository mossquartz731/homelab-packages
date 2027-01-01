# homelab-packages

Cached builds of upstream packages exposed as a Nix flake. Nothing here is patched.

| Package | Base | Why it is here | Retire when |
|---|---|---|---|
| `comin` | upstream main on nixos-26.11, x86_64 and aarch64 | unpatched, prebuilt so hosts do not compile it; main for fixes not yet released | a trusted cache provides it; return to a release tag once one contains `bfcd14d` and `86771e4` |
| `system-manager` | its release-26.11 branch on nixos-26.11, x86_64 | unpatched, prebuilt so hosts do not compile it. The overlay gives System Manager's library this build | a trusted cache provides it |
| `userborn` | the revision System Manager pins, x86_64 | unpatched, prebuilt so hosts do not compile it | a trusted cache provides it |
| `sops-install-secrets` | `sops-nix`, x86_64 and aarch64 | unpatched, prebuilt so hosts do not compile it | a trusted cache provides it |
| `openbao-plugin-secrets-github` | the project's official static binary, not built | the OpenBao GitHub App token plugin, which nixpkgs lacks | nixpkgs packages the plugin |
| `netdata` | nixos-26.11, x86_64 | Prebuilt Nixpkgs `netdataCloud` for the Proxmox profiles | A trusted cache provides the same variant |

The Netdata Agent includes its original dashboard bundle and license notices. The dashboard's [NCUL1 terms](https://app.netdata.cloud/LICENSE.txt) apply to use with Netdata. The corresponding Agent source and build patches are identified by the Netdata recipe at the `nixpkgs-stable` revision in [`flake.lock`](flake.lock).

Everything stays pinned in [`flake.lock`](flake.lock) and nothing here updates on its own, except that Renovate proposes new releases of the OpenBao plugin.

| Workflow | When | What |
|---|---|---|
| Build | push, pull request | `nix flake check` on x86_64 and aarch64 builds and tests every package. Only `main` uploads to the cache, because the `cachix` environment holds the token and admits no other branch |
