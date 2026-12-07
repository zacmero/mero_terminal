# MaltOS shell commands

On MaltOS hosts with the RTK hook installed, it automatically rewrites supported shell commands. Use shell tools
normally. Use `rtk proxy <command>` when the hook cannot rewrite a command or
when exact output is needed. For shell syntax the hook cannot rewrite, use
`rtk proxy bash -c '...'`.
