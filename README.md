# nvim-config

Personal Neovim config, built up from stock Neovim (0.12+) with the built-in
`vim.pack`. The old LazyVim setup is preserved at the `lazyvim-final` tag.

## Check a change

Run `tests/check` from the repository root with Neovim 0.12.6. Use
`tests/check --staged` for just the index. The managed dotfiles pre-commit
installer calls the latter alongside its existing branch guard and preserved
local hook once refreshed. With another hook manager, add that command to
your existing chain and propagate its exit code. Keep any secret scan.

The fast check parses Lua and validates lock revision shapes. The full check
also runs init.lua headlessly with a fresh HOME, a private log, an empty tool
path and doubles for plugin installation, module setup and language servers.
It compares declared plugin URLs against the lock and checks diagnostics and
Ruff activation requests. If adding a plugin, update both its lock and its
test double. This is a wiring test. Plugin compatibility, highlighting and
real server startup still need a separate trusted session.

The Linux PR workflow verifies the downloaded Neovim archive and runs the
same command. Requiring a passing check is a separate branch rule. An
invalid staged Lua expression failed with a valid working copy. After fixing
the index, ten local warm staged checks took 0.19 s median and 0.23 s
maximum. The full check took 0.19 s.
