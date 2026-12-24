#!/bin/bash
# Description: Use a sub-agent to complete a task. The work is logged, and output is saved to disk. If the intention is to generate text (summarize file or find bugs etc), prompt *should not* contain filename to write text ouput to, the output is captured and saved to file automatically/opaquely.
# Param: prompt - The complete and unabbreviated prompt, that contains everything necessary for the sub-agent to complete the task, must be longer than 40 char. [string] [required]
# Param: reasoning_level - Reasoning level: one of 'none', 'low', 'medium', 'high', 'xhigh' [string] [optional]
# Feature: job_id
# Feature: background
# Feature: bgdir
# Feature: path:orchard-io
echo sub-agent args: "${@@Q}"
export NOCOLOR=1
if [[ -z "$1" ]]; then
	echo "Error: missing 'prompt' parameter"
	exit 1
fi
if [[ -z "$ORCHARD_DEPTH" ]]; then
	export ORCHARD_DEPTH=2
fi
if [[ $ORCHARD_DEPTH -gt 5 ]]; then
	echo "Error: maximum depth of 5 subagents reached"
	exit 1
fi
if [[ -z "$TOOLARG_BGDIR" ]]; then
	echo "Error: missing 'bgdir' parameter"
	exit 2
fi
if [[ ! -e "$TOOLARG_BGDIR" ]]; then
	echo "Error: background directory '$TOOLARG_BGDIR' does not exist. We are in $(pwd)"
	exit 3
fi
prompt=$1
think=${2:-none}
job_id=${TOOLARG_JOB_ID}
if [[ -z $job_id ]]; then
	echo "Error: job id not provided by orchard system."
	exit 2
	job_id=$(uuidgen)
fi
SUBAGENTENV="${SUBAGENTENV:-subagent}"
if [[ ! -e "$SUBAGENTENV" ]] && [[ ! -e ~/.config/orchard/env.${SUBAGENTENV} ]]; then
	echo "Error: subagent env file does not exist. Tell user to set up subagent env file"
	exit 1
fi
orchard_flags=(
    --hide-tools -1
	-think "$think"
	-e ${SUBAGENTENV}
	-db -v --log-level warn
	--thread "$job_id"
)
export ORCHARD_DB=${PWD}/tmp/subagents.db
if [[ -n "$think" ]]; then
	export LLM_THINK=${think}
fi
output_file="${TOOLARG_BGDIR:-.}/${job_id}/output.txt"
logfile=/tmp/subagent.log
prompt_size=$(($(wc -c <<<"$prompt"))) || exit 1
if [[ $prompt_size -lt 40 ]]; then
	echo "Error: need detailed 'prompt' parameter (> 40 chars, got $prompt_size)"
	echo prompt="$prompt"
	exit 1
fi
t1=$(date +%s)
mkdir -p "${TOOLARG_BGDIR:-.}/${job_id}"
echo "Running sub-agent: $job_id at $(date)"
# run with 'subagent' env, no setsid, no backgrounding (orchard loop handles bg)
NO_COLOR=1 orchard-io "${orchard_flags[@]}" <<<"$prompt" 6>>"$logfile" 2>>"$logfile"
ec=$?
echo "Finished sub-agent run, completed after $(($(date +%s) - t1)) seconds, exit code $ec"
exit 0
