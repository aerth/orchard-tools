#!/bin/env lua
-- Description: Run a request through a (background) sub-agent, capturing the agent log in a sqlite database.
-- Param: prompt_text - The prompt to send to orchard-io [string] [required]
-- Param: thread_id - The ID of the sub-agent conversation thread [string] [optional]
-- Param: wait - Wait for sub-agent to complete the task (default:false) [boolean] [optional]
-- Param: job_id - unused, keep empty. [string] [optional]
-- Feature: job_id
-- Feature: wait
local prompt_text = arg[1] or "Say a greeting, in a few different languages from around the world. "
local thread_id = (arg[2] and arg[2] ~= "") and arg[2] or "testing"
local command = 'NO_COLOR=1 orchard-io -qqq -db --think false --thread ' .. thread_id
local handle = io.popen(command, 'w')
if handle then
	handle:setvbuf("no")
	handle:write(prompt_text)
	handle:close()
else
	print("Error: sub-agent launch failed")
end
