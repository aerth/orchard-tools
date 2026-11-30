#!/bin/env lua
-- Description: Run a request through a sub-agent and capture the output.
-- Param: thread_id - The ID of the sub-sgent conversation thread [string] [optional]
-- Param: prompt_text - The prompt to send to orchard-io [string] [optional]
local thread_id = arg[1] or "e8d6ed78-300e-4530-9a48-21d817ac5f57"
local prompt_text = arg[2] or "Say a greeting, in a few different languages from around the world. "
local command = 'NO_COLOR=1 orchard-io -qqq -db --think false --thread ' .. thread_id
local handle = io.popen(command, 'w')
if handle then
	handle:setvbuf("no")
	handle:write(prompt_text)
	handle:close()
else
	print("Error: sub-agent launch failed")
end
