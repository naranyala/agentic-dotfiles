-- LazyVim core configuration overrides
return {
    -- Disable default file explorers to use oil.nvim instead
    {
        "nvim-tree/nvim-tree.lua",
        enabled = false,
    },
    {
        "nvim-neo-tree/nvim-neo-tree.lua",
        enabled = false,
    },
}
