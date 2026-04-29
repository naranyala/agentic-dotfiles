-- oil.nvim - File explorer replacing netrw
return {
    "stevearc/oil.nvim",
    opts = {
        -- Keymaps
        default_file_explorer = true,
        skip_confirm_for_simple_edits = true,
        view_options = {
            show_hidden = true,
        },
        -- Customize the appearance
        win_options = {
            winblend = 0,
        },
        -- Keymaps in oil buffer
        keymaps = {
            ["g?"] = "actions.show_help",
            ["<CR>"] = "actions.select",
            ["<C-s>"] = { "actions.select", opts = { vertical = true }, desc = "Open file in vertical split" },
            ["<C-h>"] = { "actions.select", opts = { horizontal = true }, desc = "Open file in horizontal split" },
            ["<C-t>"] = { "actions.select", opts = { tab = true }, desc = "Open file in new tab" },
            ["<C-p>"] = "actions.preview",
            ["<C-c>"] = "actions.close",
            ["<C-l>"] = "actions.refresh",
            ["-"] = "actions.parent",
            ["_"] = "actions.open_cwd",
            ["`"] = "actions.cd",
            ["~"] = { "actions.cd", opts = { scope = "tab" }, desc = ":tcd to the current oil directory" },
            ["gs"] = "actions.change_sort",
            ["gx"] = "actions.open_external",
            ["g."] = "actions.toggle_hidden",
            ["g\\"] = "actions.toggle_trash",
        },
    },
    dependencies = { "nvim-tree/nvim-web-devicons" },
}
