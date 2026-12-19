# orchard-tools

Collection of tools for [Orchard](https://github.com/aerth/orchard).

Some, such as [web_search](./toolboxes/web/web_search.bash) and [telegram](./toolboxes/notifications/telegram.bash), require environmental variables to be placed in a .env file.
Others might require programs to be installed, such as `sqlite` or `sed`, or `bc`.

Latest versions of Orchard support filter features (`Feature: path:command_name` and `Feature: env:SOME_VAR`), to auto-filters tools so your llm will not see tools that are not available.

For each tool that requires environmental variables, the `.env` file should be placed in the same directory as the script.

Orchard automatically reads the `$ORCHARD_TOOLS` directory, scans the script into "tools" using the "tool description" and "parameter descriptions" at the top of each script file. "Feature" lines modify the tool's capabilities.

You can move tools to a ./disabled/ directory, which will be ignored by Orchard.

Note: *Since **this** toolbox directory contains `./toolboxes/`, other top-level directories are not scanned.*

## install and use

First, get orchard interface, such as [orchard-tui](https://github.com/aerth/orchard-tui) then clone [this repo](https://github.com/aerth/orchard-tools) to `~/src/otools`.

```bash
# compile and install orchard-tui
GOBIN=$HOME/bin go install -v github.com/aerth/orchard-tui@latest
# clone this starter repo
git clone https://github.com/aerth/orchard-tools ~/src/otools
```



## configure 

Set the `ORCHARD_TOOLS` environmental variable to the path where your tools live. There is no default.

Example `~/.config/orchard/env` file

```bash
ORCHARD_TOOLS=~/src/otools
ORCHARD_DB=~/.local/state/orchard/orchard.db
LLM_HOST=...
LLM_MODEL=...
LLM_API_KEY=...
```

Create a `${ORCHARD_TOOLS}/web/.env` file that contains `BRAVE_API_KEY=...` to keep it separate from other tools.

## toolboxes

Run orchard-tui using this toolbox

```bash
git clone https://github.com/aerth/orchard-tools ~/src/otools
ORCHARD_TOOLS=~/src/otools orchard-tui
```

## runtime customization

## dot env files

You can put a NON-EMPTY `.env` file in each of the toolbox inner-directories. This will isolate each toolbox's API secrets or other variables.

Useful for API keys, HTTP_PROXY,ALL_PROXY,NO_PROXY, or any other variable you might want to keep out of the git tree.

## adding tools

Add a new bash script in a named toolbox directory. The filename (minus file extension) will be the name of the tool given to the LLM. The description and parameters come from the first lines of the script. See examples: [./toolboxes/](./toolboxes/)

Notice the commented lines are at the top of each script.
These are parsed at startup, for toolcall args (object/map) to be parsed as positional arguments:

```bash
#!/usr/bin/env bash
# Description: Execute an SQL query on a SQLite database and return formatted results.
# Param: db_path - Path to the SQLite database file [string] [required]
# Param: query - The SQL query to execute [string] [required]
```

## python tools

Some tools you might want to implement in python for whatever reason.
The python scripts must have the spec comment lines like the bash scripts.

Orchard will use .venv/bin/python to run the python scripts.
After cloning this repo, enter the dir and initialize a virtual env at .venv

```bash
uv venv
```

You may use python3 venv instead, but the venv path must be `.venv` (with a dot):

```bash
python -m venv .venv
```

## Subject to change

[This toolbox repository](https://github.com/aerth/orchard-tools) might change, and tool scripts might be added or removed.
Clone the repo and write tool scripts to make your own stable toolbox, with tools for your specific workflows.

You may maintain multiple toolbox directories on your machine, this repo is only a starting point.
One agent might use one toolbox, another agent might use another toolbox. Or, a single agent might use multiple toolboxes (use `:` separator).

## Contributing

There are many improvements that can be made to each of the scripts here.
And many tools that should exist but currently do not.

Fork on your github, create Pull Request, keep it rebased.

New tools should be in ./disabled/ if the tool requires API keys or other initialization before usage.

