# OpenCode

## Private providers

`configs/opencode/.config/opencode/opencode.json` is public, so providers with
work URLs live in an untracked `~/.config/opencode/opencode.jsonc` on each
machine. OpenCode loads it after `opencode.json` and merges it in; Home Manager
leaves it alone, and `.gitignore` keeps it out of the repo where stow links
the folder.

API keys don't go into either file. Keep them in the vault and connect them
once per machine with `/connect` in the TUI (or `opencode auth login <provider>
--method key`), which stores them in OpenCode's database
(`opencode debug paths db`). `opencode auth list` shows what is connected.
