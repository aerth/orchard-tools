#!/bin/bash
# Description: search huggingface for models, or list gguf files for a known model ID
# Param: query - Example: 'Foo' (find models) or 'unsloth/Foo' (list gguf files) [string] [required]
# Feature: path:hf
ext="gguf"
id=$1
if [ -z "$id" ]; then
	echo "missing query"
	exit 1
fi

search_by_model_name() {
	local query="$1"
	echo "Downloads    Model ID"
	hf models ls --search "$query" --sort downloads --limit 30 --json 2>/dev/null |
		jq -r '.[] | "\(.downloads)\t\(.id)"'
}

list_gguf_files() {
	local repo="$1"
    #example output:
	#0.4 GB	imatrix-Qwen4-35B-A3B-Heretic.gguf
	#0.9 GB	mmproj-Qwen4-35B-A3B-Heretic-BF16.gguf
	#1.3 GB	mtp-Qwen4-35B-A3B-Heretic-Q4_K_M.gguf
	#2 GB	mtp-Qwen4-35B-A3B-Heretic-Q8_0.gguf
	hf models ls -R "$repo" --json 2>/dev/null |
		jq -r '.[] | select(.path | endswith(".'${ext}'")) |
      "\((.size / 1e9 * 10 | round) / 10) GB\t\(.path)"' | sort -h -k 1,1
}
# no slashes if spaces present
if [[ $id == */* ]] && [[ $id == *' '* ]]; then
	echo "Invalid query: use slash or space, not both"
	exit 1
fi

# if id has a slash, its a known model. otherwise, search
if [[ $id == */* ]]; then
	list_gguf_files "$id"
else
	search_by_model_name "$id"
fi
