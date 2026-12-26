#!/usr/bin/env zsh
# Startup benchmark for gwt-zsh plugin
#
# Usage: zsh scripts/startup_benchmark.zsh [samples]
#
# This script times `source gwt.plugin.zsh` inside new `zsh -f` processes and
# reports the median. It exits 1 when the higher median is 50 ms or more, and
# exits 2 when the sample count is invalid.

set -e

SCRIPT_DIR="${0:a:h}"
REPO_ROOT="$SCRIPT_DIR/.."
PLUGIN_FILE="$REPO_ROOT/gwt.plugin.zsh"
BUDGET_US=50000

samples="${1:-31}"
if [[ "$samples" != <1-> ]]; then
    echo "Usage: zsh scripts/startup_benchmark.zsh [samples]" >&2
    echo "samples must be a positive integer (default: 31)" >&2
    exit 2
fi

cd "$REPO_ROOT"

# Loading the plugin can write ~/.config/gwt/config, so it gets an empty HOME
bench_home=$(mktemp -d)
trap 'rm -rf "$bench_home"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Prints the microseconds that one `source` call takes. $1 is the plugin file.
sample_code='
    zmodload zsh/datetime
    if [[ "$2" == "with compinit" ]]; then
        autoload -Uz compinit && compinit -u -D
    fi
    start=$EPOCHREALTIME
    source "$1" > /dev/null
    end=$EPOCHREALTIME
    (( $+functions[gwt] )) || exit 1
    printf "%.0f\n" $(( (end - start) * 1000000 ))
'

highest_median=0
for state in "without compinit" "with compinit"; do
    times=()
    for (( i = 0; i < samples; i++ )); do
        if ! elapsed=$(env -i HOME="$bench_home" PATH="$PATH" TERM="${TERM:-dumb}" \
            zsh -f -c "$sample_code" zsh "$PLUGIN_FILE" "$state"); then
            echo "Error: gwt is not defined after sourcing $PLUGIN_FILE" >&2
            exit 1
        fi
        times+=("$elapsed")
    done

    times=("${(@n)times}")
    median=$(( (times[(samples + 1) / 2] + times[samples / 2 + 1]) / 2 ))
    (( median > highest_median )) && highest_median=$median

    printf '%16s  median %6.2f ms  min %6.2f ms  max %6.2f ms  samples %d\n' "$state" \
        $(( median / 1000.0 )) $(( times[1] / 1000.0 )) $(( times[-1] / 1000.0 )) "$samples"
done

budget_ms=$(( BUDGET_US / 1000 ))
if (( highest_median >= BUDGET_US )); then
    printf '\nOver budget: the higher median is %.2f ms, and the target is under %d ms\n' \
        $(( highest_median / 1000.0 )) "$budget_ms"
    exit 1
fi
printf '\nWithin budget: the higher median is %.2f ms, and the target is under %d ms\n' \
    $(( highest_median / 1000.0 )) "$budget_ms"
