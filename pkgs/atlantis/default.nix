{ atlantis }:

# renovate: datasource=github-releases depName=runatlantis/atlantis
assert atlantis.version == "0.49.0";
atlantis.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./github-pending-apply.patch ];
  postCheck = (old.postCheck or "") + ''
    go test ./server/events -run '^TestPlanCommandRunner_PendingApplyStatus$' -count=1
  '';
})
