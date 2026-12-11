#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_JAVA_SYMBOL:='󰬷'}

if (( $+functions[zpm] )); then
  zpm load zpm-zsh/colors
  zpm load zpm-zsh/helpers
fi

typeset -g pr_java=''
typeset -g _pr_java_key=''
typeset -g _pr_java_version=''

function _pr_java() {
  pr_java=''

  (( $+commands[java] )) || return 0
  is-recursive-exist pom.xml build.gradle build.gradle.kts || return 0

  # The version is looked up again only when the directory or the java binary changes.
  local key="$PWD|${commands[java]}"
  if [[ $key != "$_pr_java_key" ]]; then
    local first
    first=${"$(command java -version 2>&1)"%%$'\n'*}
    if [[ $first == *\"*\"* ]]; then
      first=${first#*\"}
      _pr_java_version=${first%%\"*}
    else
      _pr_java_version=''
    fi
    _pr_java_key=$key
  fi

  [[ -n $_pr_java_version ]] || return 0

  pr_java=" %{${c[red]}${c[bold]}%}${PR_JAVA_SYMBOL//\%/%%}%{${c[reset]}%} %{${c[red]}${c[bold]}%}$_pr_java_version%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _pr_java
add-zsh-hook precmd _pr_java
_pr_java
