# homelab-packages

Cached builds of upstream packages exposed as a Nix flake. Each patch stays here until the corresponding fix lands upstream.

| Package | Base | Fix | Retire when |
|---|---|---|---|
| `atlantis` | nixpkgs, x86_64 | `--pending-apply-status` clears stale GitHub success before a project plan | upstream invalidates the previous GitHub apply before replanning |
| `atlantis` | GitHub, approved PRs | A repository owner’s explicit `apply -p` can proceed before CI passes. Other callers see the blocking checks and their states. Plan checks, policy checks and merge protection remain in force. | upstream supports [owner-aware apply](https://github.com/runatlantis/atlantis/issues/4116) and [named blockers](https://github.com/runatlantis/atlantis/issues/7315) |
| `comin` | nixos-26.11, x86_64 and aarch64 | upstream main, for fixes not yet released; only successful activations count as deployed, queued rollbacks win, and garbage collected history keeps no system profiles | upstream does all three; return to a release tag once one contains `bfcd14d` and `86771e4` |
| `system-manager` | nixos-26.11, x86_64 | failed service or Userborn restarts fail activation. The overlay gives System Manager's library this build | upstream activation reports those failures |
| `userborn` | the revision System Manager pins, x86_64 | unpatched, prebuilt so hosts do not compile it | a trusted cache provides it |
| `sops-install-secrets` | `sops-nix`, x86_64 and aarch64 | unpatched, prebuilt so hosts do not compile it | a trusted cache provides it |
| `gitea-runner` | Gitea's official static binary, not built | the 6.x runner, which nixpkgs does not ship yet | nixpkgs carries the 6.x line |
| `openbao-plugin-secrets-github` | the project's official static binary, not built | the OpenBao GitHub App token plugin, which nixpkgs lacks | nixpkgs packages the plugin |
| `netdata` | nixos-26.11, x86_64 | Prebuilt Nixpkgs `netdataCloud` for the Proxmox profiles | A trusted cache provides the same variant |

The Netdata Agent includes its original dashboard bundle and license notices. The dashboard's [NCUL1 terms](https://app.netdata.cloud/LICENSE.txt) apply to use with Netdata. The corresponding Agent source and build patches are identified by the Netdata recipe at the `nixpkgs-stable` revision in [`flake.lock`](flake.lock).

Everything stays pinned: nothing here updates on its own. Each recipe asserts the upstream version its patch was written for, and Renovate opens a PR when upstream releases a newer one. That PR fails its build until someone moves the nixpkgs pin and either drops the patch (fixed upstream) or rebases it.

| Workflow | When | What |
|---|---|---|
| Build | push, pull request | `nix flake check` on x86_64 and aarch64 builds and tests every package. Only runs on `main` upload to the cache |
