#!/bin/bash
# Description: Use a sub-agent to complete a task.
# Param: prompt - The complete and unabbreviated prompt, that contains everything necessary for the sub-agent to complete the task [string] [required]
# Param: wait - Wait for sub-agent to complete the task (default 'false') [boolean] [optional]
# Param: job_id - unused, keep empty. [string] [optional]
# Feature: job_id
# Feature: wait
if [[ -z "$2" ]]; then
	echo "Error: missing 'prompt' parameter"
	exit 1
fi
prompt=$1
waitfor=$2
if [[ -z $waitfor ]]; then
	waitfor=false
fi
job_id=$3
logfile="/tmp/olog.${job_id}.log"
prompt_size=$(($(wc -c <<<"$prompt"))) || exit 1
if [[ $prompt_size -lt 40 ]]; then
	echo "Error: need detailed 'prompt' parameter (> 40 chars, got $prompt_size)"
	echo prompt="$prompt"
	exit 1
fi
if [[ "$waitfor" == "true" ]]; then
	# hide think for waitfor=true
    output=$(orchard-io -db --hide-think --thread "$job_id" <<<"$prompt" 2>"$logfile")
	lines=$(wc -l <<<"$output")
	if [ $lines -gt 100 ]; then
		output=$(tail -n 100<<<"$output")
	fi
	echo "Done with sub-agent task, log is at ${logfile@Q}"
	echo "Job $job_id complete: $output"
else
	# all log to logfile, all db too
	(orchard-io -db --thread "$job_id" <<<"$prompt" >"$logfile") & disown
	echo "Created job_id: $job_id"
	echo "When job is finished, check conversation thread $job_id in ${ORCHARD_DB:-"the conversation database"}."
fi
