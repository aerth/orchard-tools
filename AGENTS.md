# Welcome to $ORCHARD_TOOLS


Put all tools into ./toolboxes/ directory, organized into subdirectories for category/scope.
Each subcategory should be single-word slug keep things simple.
Use top level ./disabled/ to ensure tools are *not* loaded by Orchard AI agent.
Use ./toolboxes/private/ (or disabled) to keep the tools out of git

A script named `./toolboxes/foo/get_latest_foo.bash` will be seen by the LLM as a tool named `get_latest_foo`.

Orchard Toolbox scripts each have special *commented lines* at the top of the file.
These lines are parsed by Orchard, making them available for an LLM to call as a tool function.

`air_conditioner.bash` provides the `air_conditioner` tool
```bash
#!/bin/bash
# Description: Turns on the air conditioner
# Param: target_temperature - The temperature to set the thermostat [integer] [required]
```

Orchard Tools must have at least, a Description.
Usually, the tool will have at least one Param.
Each Param has a name, description, type, and optional/required

A Param's type (in brackets) can be a `string` or `integer` or `boolean`.
A Param can be `[optional]` or `[required]`.

## Feature lines

`Feature:` lines modify a tool's capabilities and are managed opaquely by Orchard.
`# Feature: path:command_name` requires the named command/binary to exist in PATH before the tool is exposed.
`# Feature: env:SOME_VAR` requires one of the tool's .env files to define that variable.

```bash
# Feature: path:git
# Feature: env:BRAVE_API_KEY
```

When creating a new script, check how the existing scripts look (head -n 10) to see the proper format for parsing arguments.

Each tool should work when called from the script interpreter directly from any directory.

Example:
```
bash ${ORCHARD_TOOLS:-.}/toolboxes/basic/notify_send.bash "Hello" "World"
```

## Error Handling

In the event of an error, a tool script may print a message with 'Error: ' prefix and exit code 0.

## Important

In this directory are the source files for the tools you are currently running as Orchard. Do not be confused by this. When modifying existing tools, avoid using the shell tool function call (e.g. `bash ./path/to/notify_send.bash`), preferring to test the tools natively, as a tool function call (e.g. `notify_send`). 

## Scratch space

You may use ./tmp/ as a temporary scratch directory. Do not clean up after yourself.

## JSON spec files and Binary Executable Tools

A neighbor spec file is a file with the same name, but with a `.spec.json` extension with a normal tool spec.

A program may be used as a tool, but it requires a neighbor spec file. Not all programs will work properly as tools, and will still require a bash/python wrapper.

A script may also use a spec file, omitting extension: `(foo.py + foo.spec.json)`

For a hypothetical `toolboxes/basic/read_file` binary executable tool, the spec file might look like this:

toolboxes/basic/read_file.spec.json
```json
{"name": "read_file", description: "Reads a file", params: [{"name": "file_path", description: "The path to the file to read", type: "string", required: true}]}
```
