#!/bin/bash
# Description: Attach image to the conversation so it may be viewed by you (the assistant)
# Param: image_path - the path to the image [string] [required]
# Feature: path:file
# Feature: output_image
if [[ ! -e "$1" ]]; then
	echo "Error: File $1 does not exist."
	exit 1
fi
typ=$(file -b --mime-type $1) 
if [[ "$typ" != *image* ]]; then
	echo "Error: $1 is not an image."
	exit 1
fi
# stderr becomes tool message content
echo "Image $1" 1>&2
# stdout becomes image attachment (if its an image..)
cat $1
