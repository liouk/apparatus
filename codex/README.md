# codex

## Config template

If your `config.toml` already has a `[features]` or `[tui]` table, merge the template settings into the existing tables. Otherwise, run this from the `codex/` directory to append the template.

```shell
{ printf '\n'; cat config.template.toml; } >> "${CODEX_HOME:-$HOME/.codex}/config.toml"
```

## Zsh profile selector

The Zsh function opens an `fzf` profile picker when you run `codex` interactively with no arguments and at least one profile exists.

Run this from the `codex/` directory to link the selector into your Zsh configuration.

```shell
ln -s "$PWD/codex-profile-selector.zsh" "$HOME/.zsh/conf.d/"
```
