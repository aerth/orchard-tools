#!/bin/bash
# Description: Use a sub-agent to complete a task.
# Param: prompt - The complete and unabbreviated prompt, that contains everything necessary for the sub-agent to complete the task [string] [required]
# Param: wait - Wait for sub-agent to complete the task (default 'false') [boolean] [optional]
# Param: job_id - unused, keep empty. [string] [optional]
# Feature: job_id
# Feature: wait
if [[ -z "$1" ]]; then
	echo "Error: missing 'prompt' parameter"
	exit 1
fi
prompt=$1
waitfor=$2
if [[ -z $waitfor ]]; then
	waitfor=true ## TODO: this is reversed in orchard-ai!
fi
export LLM_THINK=high
job_id=$3
if [[ -z $job_id ]]; then
	job_id=$(uuidgen)
fi
export ORCHARD_DB=${PWD}/tmp/subagents.db
mkdir -p tmp
logfile=/tmp/subagent.log
output_file="/tmp/orchard.subagent.${job_id}.txt"
prompt_size=$(($(wc -c <<<"$prompt"))) || exit 1
if [[ $prompt_size -lt 40 ]]; then
	echo "Error: need detailed 'prompt' parameter (> 40 chars, got $prompt_size)"
	echo prompt="$prompt"
	exit 1
fi

runit() {
	nohup sh -c "NO_COLOR=1 orchard-io -db --log-level warn --thread \"$job_id\" <<<\"$prompt\" 1>\"$output_file\" 2>>\"$logfile\" &" &
}

echo "Background job starting: $job_id"
# all log to logfile, all db too
runit &
#(NO_COLOR=1 orchard-io -db --log-level warn --thread "$job_id" <<<"$prompt" 2>&1 >"$logfile") &
echo "Created job_id: $job_id"
echo "Using sqlite, chat_messages table, WHERE thread = '$job_id' ORDER BY created_at ASC;, db file: ${ORCHARD_DB}"
echo "Log file: $logfile"
echo "Final output will be in output file: $output_file"
echo "Depending on the complexity of the prompt, this may take a while. Output file will be empty until then."
echo "You must read the output file to see the final result."
disown
exit 0
