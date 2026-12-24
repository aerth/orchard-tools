#!/bin/bash
# Description: Wait for existing sub-agents to finish their work. Only to be called when using multiple subagents, or after discussing with user.
# Param: subagent_id - required UUID to wait for the job to be finished [string] [required]
# Feature: jobs_list
# Feature: path:orchard-io
jobs_list=${TOOLARG_JOBS_LIST:-}
wait_for_job_id=$1
if [[ -z "$wait_for_job_id" ]]; then
	echo "All Current Jobs: ${jobs_list}"
	echo "Error: missing 'subagent_id' parameter" >&2
	exit 1
fi
echo "Waiting for job: ${wait_for_job_id}"
grep -q "${wait_for_job_id}" <<<"${jobs_list}" || {
	echo "All Current Jobs: ${jobs_list}"
	echo "Warning: Did not find Job, will check further..."
}
t1=$(date +%s)
orchard-io --log-level debug --wait-for-job "${wait_for_job_id}" |& tee -a /tmp/subagent.log
ec=$?
if [[ $ec -ne 0 ]]; then
	echo "Waiting for job failed: code $?"
	exit 1
fi
echo "Job finished: ${wait_for_job_id}"
echo "Waited for: $(($(date +%s) - t1)) seconds"
#echo -e '\n\n\n\n---\n'
#echo "Output of job ${wait_for_job_id}:"
#orchard-io --print-job-output "${wait_for_job_id}" | tee -a /dev/tty
#echo -e '\n---\n\n\n\n'
