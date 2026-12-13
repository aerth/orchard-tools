#!/bin/bash
# Description: Use a sub-agent to complete a task.
# Param: prompt - The complete and unabbreviated prompt, that contains everything necessary for the sub-agent to complete the task, must be longer than 40 char. [string] [required]
# Param: reasoning_level - Reasoning level: one of 'none', 'low', 'medium', 'high', 'xhigh' [string] [optional]
# Feature: job_id
# Feature: wait
# Feature: bgdir
# Feature: path:orchard-io
echo sub-agent args: "${@@Q}"
if [[ -z "$1" ]]; then
	echo "Error: missing 'prompt' parameter"
	exit 1
fi
if [[ -z "$ORCHARD_DEPTH" ]]; then
	ORCHARD_DEPTH=0
fi
if [[ $ORCHARD_DEPTH -gt 5 ]]; then
	echo "Error: maximum depth of 5 subagents reached"
	exit 1
fi
prompt=$1
think=${2:-none}
job_id=${TOOLARG_JOB_ID}
if [[ -z $job_id ]]; then
	echo "Error: job id not provided by orchard system."
	exit 2
	job_id=$(uuidgen)
fi
export ORCHARD_ENV=subagent
export ORCHARD_DB=${PWD}/tmp/subagents.db
export LLM_THINK=${think}
logfile="${TOOLARG_BGDIR:-.}/${job_id}working.log"
output_file="${TOOLARG_BGDIR:-.}/${job_id}/output.txt"
prompt_size=$(($(wc -c <<<"$prompt"))) || exit 1
if [[ $prompt_size -lt 40 ]]; then
	echo "Error: need detailed 'prompt' parameter (> 40 chars, got $prompt_size)"
	echo prompt="$prompt"
	exit 1
fi
t1=$(date +%s)
mkdir -p "${TOOLARG_BGDIR:-.}/${job_id}"
echo "Running sub-agent: $job_id at $(date)"
#echo "Prompt: $prompt"
NO_COLOR=1 orchard-io --hide-tools -1 -think "$think" -e subagent -db -v --log-level warn --thread "$job_id" <<<"$prompt" 6>>"$logfile" 2> >(tee -a "$logfile" >>/dev/tty) | tee -a "$output_file"
ec=$?
if [[ $ec -ne 0 ]]; then
	env | grep -e ORCHARD -e TOOLARG
	sleep 1
	echo
	echo "sub-agent run failed after $(($(date +%s) - t1)) seconds, exit code $ec"
	exit 0 # 0
fi
echo
echo "sub-agent run completed after $(($(date +%s) - t1)) seconds"
exit 0
