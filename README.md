# homelab-packages

Cached builds of upstream packages exposed as a Nix flake. Each patch stays here until the corresponding fix lands upstream.

| Package | Base | Fix | Retire when |
|---|---|---|---|
| `atlantis` | nixpkgs, x86_64 | `--pending-apply-status` clears stale GitHub success before a project plan | upstream invalidates the previous GitHub apply before replanning |
| `atlantis` | GitHub, approved PRs | Once GitHub's review rules count the PR as approved, an explicit `apply -p` comment can proceed before CI passes, whoever writes it. An unapproved or conflicting PR is refused, and a refusal names the review, state or checks that block it. Plan checks, policy checks and merge protection remain in force. | upstream lets an approved PR apply while required checks are outstanding ([related request](https://github.com/runatlantis/atlantis/issues/4116)) and supports [named blockers](https://github.com/runatlantis/atlantis/issues/7315) |
| `gitea` | nixpkgs, unpatched | Gitea 28.x, which nixos-26.05 does not ship; a running 28.x database cannot move back to 1.x | the stable channel carries 28.x |
| `comin` | nixos-26.05, x86_64 and aarch64 | protect active builds and queued rollbacks | upstream preserves in-flight generations and compares completed deployments |
| `system-manager` (overlay) | nixos-26.05 | failed service or Userborn restarts fail activation | upstream activation reports those failures |
| `gitea-runner` | Gitea's official static binary, not built | the 6.x runner, which nixpkgs does not ship yet | nixpkgs carries the 6.x line |
| `openbao-plugin-secrets-github` | the project's official static binary, not built | the OpenBao GitHub App token plugin, which nixpkgs lacks | nixpkgs packages the plugin |
| `netdata` | nixos-26.05, x86_64 | Prebuilt Nixpkgs `netdataCloud` for the Proxmox profiles | A trusted cache provides the same variant |

The Netdata Agent includes its original dashboard bundle and license notices. The dashboard's [NCUL1 terms](https://app.netdata.cloud/LICENSE.txt) apply to use with Netdata. The corresponding Agent source and build patches are identified by the Netdata recipe at the `nixpkgs-stable` revision in [`flake.lock`](flake.lock).

Everything stays pinned: nothing here updates on its own. Each recipe asserts the upstream version its patch was written for, and Renovate opens a PR when upstream releases a newer one. That PR fails its build until someone moves the nixpkgs pin and either drops the patch (fixed upstream) or rebases it.

| Workflow | When | What |
|---|---|---|
| Build | push, pull request | `nix flake check` on x86_64 and aarch64 builds and tests every package |
