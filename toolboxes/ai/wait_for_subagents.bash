#!/bin/bash
# Description: wait for existing sub-agents to finish their work
# Param: subagent_id - required UUID to wait for the job to be finished [string] [required]
# Param: jobs_list - list of jobs that exist, ignore. [hidden] [optional]
# Param: job_id - unused, keep empty. [hidden] [optional]
# Feature: jobs_list
# Feature: job_id
# Feature: path:orchard-io
echo "All Current Jobs: $2"
echo "Waiting for job: $1"
grep -q "$1" <<< "$2" || exit 0
t1=$(date +%s)
orchard-io --wait-for-job "${1}"
echo "Job finished: $1"
echo "Waited for: $(( $(date +%s) - t1 )) seconds"
echo -e '\n\n\n\n---\n'
echo "Output of job ${1}:"
orchard-io --print-job-output "${1}" | tee -a /dev/tty
echo -e '\n---\n\n\n\n'
set -u

