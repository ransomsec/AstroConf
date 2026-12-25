#!/usr/bin/env bash
set -euo pipefail

# Headless smoke tests for this Neovim configuration.
# Run after updating plugins, Neovim, or AstroNvim.

NVIM_BIN="${NVIM_BIN:-nvim}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/nvim-config-check.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

if ! command -v "$NVIM_BIN" >/dev/null 2>&1; then
  echo "error: '$NVIM_BIN' was not found in PATH" >&2
  exit 1
fi

echo "Neovim: $("$NVIM_BIN" --version | head -n 1)"
echo "Config: $ROOT"

run_check() {
  local label="$1"
  shift
  local output
  if ! output="$("$@" 2>&1)"; then
    echo "FAIL: $label" >&2
    if [[ -n "$output" ]]; then
      echo "$output" >&2
    fi
    exit 1
  fi
  echo "PASS: $label"
}

cat >"$TMP_DIR/startup.lua" <<'LUA'
local function finish(ok, err)
  if not ok then
    io.stderr:write(tostring(err) .. "\n")
    vim.cmd("cquit 1")
  end
  vim.cmd("qa!")
end

local ok, err = xpcall(function()
  vim.wait(400)
  assert(vim.v.errmsg == "", "startup errmsg: " .. vim.v.errmsg)

  local eval_ok, statusline = pcall(vim.api.nvim_eval_statusline, vim.o.statusline, {})
  assert(eval_ok, "statusline eval failed: " .. tostring(statusline))
  assert(
    statusline.str:match("%d%d:%d%d"),
    "clock is missing from statusline: " .. statusline.str
  )

  local plugins = require("lazy.core.config").plugins
  local better_escape = plugins["better-escape.nvim"]
  assert(
    better_escape == nil or better_escape.enabled == false,
    "better-escape.nvim should remain disabled"
  )
  assert(package.loaded["better-escape"] == nil, "better-escape should not be loaded")
end, debug.traceback)

finish(ok, err)
LUA

cat >"$TMP_DIR/markdown.lua" <<'LUA'
local function finish(ok, err)
  if not ok then
    io.stderr:write(tostring(err) .. "\n")
    vim.cmd("cquit 1")
  end
  vim.cmd("qa!")
end

local ok, err = xpcall(function()
  vim.wait(500)
  -- Neovim 0.13's bundled markdown ftplugin can leave this harmless message
  -- in v:errmsg even though it uses `silent!` while cleaning up mappings.
  local known_mapping_notice = vim.v.errmsg == "E31: No such mapping"
  assert(vim.v.errmsg == "" or known_mapping_notice, "markdown startup errmsg: " .. vim.v.errmsg)
  assert(package.loaded["render-markdown"] ~= nil, "render-markdown did not lazy-load for markdown")
  assert(package.loaded["mini.icons"] ~= nil, "mini.icons dependency did not load")
  assert(package.loaded["mini"] == nil, "full mini.nvim should not load")
end, debug.traceback)

finish(ok, err)
LUA

cat >"$TMP_DIR/non_markdown.lua" <<'LUA'
local function finish(ok, err)
  if not ok then
    io.stderr:write(tostring(err) .. "\n")
    vim.cmd("cquit 1")
  end
  vim.cmd("qa!")
end

local ok, err = xpcall(function()
  vim.wait(500)
  assert(vim.v.errmsg == "", "text startup errmsg: " .. vim.v.errmsg)
  assert(package.loaded["render-markdown"] == nil, "render-markdown loaded for a non-markdown file")
end, debug.traceback)

finish(ok, err)
LUA

cat >"$TMP_DIR/neotree.lua" <<'LUA'
local function finish(ok, err)
  if not ok then
    io.stderr:write(tostring(err) .. "\n")
    vim.cmd("cquit 1")
  end
  vim.cmd("qa!")
end

local ok, err = xpcall(function()
  vim.wait(250)
  vim.cmd("Neotree show")
  local manager = require("neo-tree.sources.manager")
  local state = manager.get_state("filesystem")
  local bufnr = assert(state.bufnr, "neo-tree buffer was not created")
  for _, mapping in ipairs(vim.api.nvim_buf_get_keymap(bufnr, "n")) do
    assert(
      mapping.lhs ~= " " and mapping.lhs ~= "<Space>",
      "Space is still mapped in neo-tree: " .. vim.inspect(mapping)
    )
  end
  assert(vim.v.errmsg == "", "neo-tree errmsg: " .. vim.v.errmsg)
end, debug.traceback)

finish(ok, err)
LUA

printf '# Check\n\nHello **markdown**\n' >"$TMP_DIR/check.md"
printf 'plain text\n' >"$TMP_DIR/check.txt"
printf 'plain text\n' >"$TMP_DIR/check_dir_sample.txt"

run_check "startup, statusline clock, disabled better-escape" \
  "$NVIM_BIN" --headless -c "luafile $TMP_DIR/startup.lua"
run_check "markdown lazy-loads render-markdown with standalone mini.icons" \
  "$NVIM_BIN" --headless "$TMP_DIR/check.md" -c "luafile $TMP_DIR/markdown.lua"
run_check "render-markdown stays unloaded for non-markdown files" \
  "$NVIM_BIN" --headless "$TMP_DIR/check.txt" -c "luafile $TMP_DIR/non_markdown.lua"
run_check "neo-tree Space workaround is active" \
  "$NVIM_BIN" --headless "$TMP_DIR/check_dir_sample.txt" -c "luafile $TMP_DIR/neotree.lua"

echo "All checks passed."
