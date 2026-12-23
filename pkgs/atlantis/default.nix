{ atlantis }:

# renovate: datasource=github-releases depName=runatlantis/atlantis
assert atlantis.version == "0.50.0";
atlantis.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./github-pending-apply.patch ./github-approved-ci.patch ];
  postCheck = (old.postCheck or "") + ''
    go test ./server/events ./server/events/vcs/github -run '^Test(PlanCommandRunner_PendingApplyStatus|ApprovedApply|ApplyCommandRunner_ApprovedApplyRunsBeforeCI|RequiredCheckBlocker|Client_PullIsMergeable.*)$' -count=1
  '';
})
