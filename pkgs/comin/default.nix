comin:
let
  # v0.15.0 still hardcodes 0.14.0 in its derivation and binary.
  # renovate: datasource=github-releases depName=nlewo/comin
  version = "0.15.0";
in
assert comin.version == "0.14.0";
comin.overrideAttrs (oldAttrs: {
  inherit version;
  __intentionallyOverridingVersion = true;
  ldflags = builtins.map (builtins.replaceStrings [ oldAttrs.version ] [ version ]) oldAttrs.ldflags;
  patches = (oldAttrs.patches or []) ++ [
    # A commit fetched mid-build could be garbage-collected before
    # evaluation, leaving the host stuck on its previous generation.
    # Remove once upstream stops the running build before storing a new
    # generation.
    ./comin-generation-race.patch
  ];
  doCheck = true;
  checkFlags = [ "-run=^(TestConfig|TestFetchReloadsTokenFile|TestManagerStopsBuildBeforeCreatingFetchedGeneration|TestDeployer(ComparesLatestCompletedDeployment|RestoredDeploymentComparison|QueuedRevertWins|ComparisonDuringActivation))$" ];
})
