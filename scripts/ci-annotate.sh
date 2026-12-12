#!/usr/bin/env bash
# Turns compiler and test failures from log files into GitHub Actions annotations.
# Annotations are visible in the run summary and readable via the public API without a token:
#   GET /repos/{owner}/{repo}/check-runs/{id}/annotations
# Usage: ci-annotate.sh <logfile>...

# Escape characters that GitHub workflow commands treat specially.
escape() {
  local s="$1"
  s="${s//'%'/'%25'}"
  s="${s//$'\r'/'%0D'}"
  s="${s//$'\n'/'%0A'}"
  printf '%s' "$s"
}

error_re='^(.+):([0-9]+):([0-9]+): (error|warning): (.*)$'
concurrency_re='Sendable|isolat|data race|concurrency'

for log in "$@"; do
  [ -f "$log" ] || continue

  # Compiler diagnostics: all errors, and warnings that point at concurrency problems.
  grep -E ': (error|warning): ' "$log" | sort -u | head -40 | while IFS= read -r line; do
    if [[ "$line" =~ $error_re ]]; then
      # Copy captures first: a second `=~` would overwrite BASH_REMATCH.
      path="${BASH_REMATCH[1]#"$PWD"/}"
      row="${BASH_REMATCH[2]}"
      col="${BASH_REMATCH[3]}"
      level="${BASH_REMATCH[4]}"
      msg="${BASH_REMATCH[5]}"
      if [[ "$level" == "warning" && ! "$msg" =~ $concurrency_re ]]; then
        continue
      fi
      echo "::${level} file=${path},line=${row},col=${col}::$(escape "$msg")"
    else
      echo "::error::$(escape "$line")"
    fi
  done

  # Swift Testing failures (e.g. "✘ Test foo() recorded an issue at File.swift:12:5: ...").
  grep -E '✘|Issue recorded|Test run with .* failed' "$log" | sort -u | head -30 | while IFS= read -r line; do
    echo "::error title=Test failure::$(escape "$line")"
  done

  # Package resolution and linker problems have no file/line.
  grep -E 'error: (could not resolve|no such module|Undefined symbols|the package)' "$log" | sort -u | head -10 | while IFS= read -r line; do
    echo "::error title=Build setup::$(escape "$line")"
  done
done
exit 0
