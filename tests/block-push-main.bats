#!/usr/bin/env bats

HOOK="$BATS_TEST_DIRNAME/../dot_claude/hooks/block-push-main"

setup() {
  repo="$BATS_TEST_TMPDIR/repo"
  git init -q -b main "$repo"
  git -C "$repo" -c user.email=t@t -c user.name=t commit -q --allow-empty -m init
}

run_hook() {
  jq -n --arg c "$1" --arg d "${2:-$repo}" '{tool_name: "Bash", tool_input: {command: $c}, cwd: $d}' | "$HOOK"
}

assert_denied() {
  run run_hook "$@"
  [ "$status" -eq 0 ]
  [ "$(jq -r '.hookSpecificOutput.permissionDecision' <<<"$output")" = deny ]
}

assert_allowed() {
  run run_hook "$@"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

on_branch() {
  git -C "$repo" switch -q -c "$1"
}

@test "explicit main refspec is denied" { assert_denied "git push origin main"; }
@test "explicit master refspec is denied" { assert_denied "git push origin master"; }
@test "src:main refspec is denied" { on_branch feat; assert_denied "git push origin feat:main"; }
@test "HEAD:refs/heads/main is denied" { on_branch feat; assert_denied "git push origin HEAD:refs/heads/main"; }
@test "forced +main is denied" { assert_denied "git push --force origin +main"; }
@test "deleting main is denied" { assert_denied "git push origin :main"; }
@test "--delete main is denied" { assert_denied "git push --delete origin main"; }
@test "--all is denied" { on_branch feat; assert_denied "git push --all origin"; }
@test "bare push on main is denied" { assert_denied "git push"; }
@test "push to remote on main is denied" { assert_denied "git push -u origin"; }
@test "HEAD while on main is denied" { assert_denied "git push origin HEAD"; }
@test "inside a compound command is denied" { on_branch feat; assert_denied "bun test && git push origin main"; }
@test "git -C into a repo on main is denied" { assert_denied "git -C $repo push" "/"; }
@test "cd into a repo on main is denied" { assert_denied "cd $repo && git push" "/"; }

@test "feature branch push is allowed" { on_branch feat; assert_allowed "git push -u origin feat"; }
@test "bare push on a feature branch is allowed" { on_branch feat; assert_allowed "git push"; }
@test "HEAD on a feature branch is allowed" { on_branch feat; assert_allowed "git push origin HEAD"; }
@test "branch named like main-fix is allowed" { on_branch main-fix; assert_allowed "git push origin main-fix"; }
@test "gh pr merge is allowed" { assert_allowed "gh pr merge 12 --squash --delete-branch"; }
@test "git pull on main is allowed" { assert_allowed "git pull origin main"; }
@test "non-git command mentioning push is allowed" { assert_allowed "echo 'git push origin main' > notes.txt"; }
