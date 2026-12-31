comin:
# The comin input follows upstream main for fixes that v0.15.0 lacks (bfcd14d,
# 86771e4). Return it to a release tag once a release contains both.
# Renovate raises this version when upstream releases; the assert then fails.
# renovate: datasource=github-releases depName=nlewo/comin
assert comin.version == "0.15.0";
comin.overrideAttrs (oldAttrs: {
  patches = (oldAttrs.patches or []) ++ [
    # A failed or running activation does not count as deployed, and a newer
    # queued request replaces the pending one. Remove once upstream does both.
    # Upstream declined the failed case (nlewo/comin#219): to drop that part,
    # retry by hand with `comin deployment submit-latest`.
    # The same patch stops garbage collected history records from keeping their
    # system profile links, which are Nix GC roots and can fill a small disk.
    # Remove that part once upstream's retention releases those profiles.
    ./comin-deployer-comparison.patch
  ];
  doCheck = true;
  checkFlags = [ "-run=^(TestConfig|TestFetchReloadsTokenFile|TestDeploymentProfilePathsSkipGarbageCollected|TestDeployer(ComparesLatestCompletedDeployment|RestoredDeploymentComparison|QueuedRevertWins|ComparisonDuringActivation))$" ];
})
