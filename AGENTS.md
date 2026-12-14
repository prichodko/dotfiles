## Structure

- Prefer built-in mise features over custom automation.
- Keep global CLI tools in `mise/conf.d/core.toml`. Mark Mac-only tools with `os = "macos"`.
- Keep platform packages and settings in `mise.macos.toml` and `mise.linux.toml`.

## Validation

- Run `mise run dotfiles:check` before committing.
- Run `mise doctor project` to check machine health.

## Safety

- Preserve unrelated working-tree changes.
- Do not push changes without explicit authorization.
- Do not create, restart, resize, or remove a real machine without explicit authorization.
