-- Workaround for Neo-tree not normalizing mapping keys on Neovim 0.13
-- (`vim.tbl_get` no longer accepts a table path in neo-tree 3.42.0).
-- AstroNvim disables `<Space>` in Neo-tree, but without normalization it does
-- not override Neo-tree's default `<space> = "toggle_node"` mapping, which can
-- error if pressed before the tree has finished loading.
return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    window = {
      mappings = {
        ["<space>"] = false,
      },
    },
  },
}
