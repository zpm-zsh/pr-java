#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT
export CALLS="$root/calls" TOOLCHAIN="$root/toolchain"
mkdir -p "$root/bin" "$root/proj/sub" "$root/plain"
print -r -- $'#!/bin/sh\necho x >> "$CALLS"\necho \'openjdk version "21.0.1" 2023-10-17\' >&2\necho \'OpenJDK Runtime Environment\' >&2' >| "$root/bin/java"
chmod +x "$root/bin/java"
print '<project/>' >| "$root/proj/pom.xml"

path=( "$root/bin" $path )
hash -r
cd "$root/proj/sub"
load_plugin pr-java

run_hooks
assert_match '21\.0\.1' "$(plain "$pr_java")" 'version shown below a directory with pom.xml'
assert_eq ' ' "${pr_java[1]}" 'segment starts with one space'

cd "$root/plain"
run_hooks
assert_eq '' "$pr_java" 'hidden outside a Java project'

cd "$root/proj"
command rm -f pom.xml
print 'plugins {}' >| build.gradle.kts
run_hooks
assert_match '21\.0\.1' "$(plain "$pr_java")" 'build.gradle.kts marks a project'

# A subdirectory of the same project does not run the version command again.
cd "$root/proj"
run_hooks
local calls_before=$(wc -l < "$root/calls")
cd "$root/proj/sub"
run_hooks
assert_eq "$calls_before" "$(wc -l < "$root/calls")" 'cd inside a project does not call java again'

PR_JAVA_SYMBOL='%'
run_hooks
assert_match '%' "$(plain "$pr_java")" 'a literal % in the symbol is shown'
assert_eq 0 "$(plain "$pr_java" | grep -c '%{')" 'a literal % does not open a prompt escape'

PR_JAVA_SYMBOL=JAVASYM
run_hooks
assert_match 'JAVASYM' "$(plain "$pr_java")" 'symbol assigned after load takes effect'

harness_finish
