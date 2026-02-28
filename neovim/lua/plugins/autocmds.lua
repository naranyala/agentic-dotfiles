-- Custom autocmds for oil.nvim
return {
    {
        "stevearc/oil.nvim",
        event = "VeryLazy",
        config = function()
            require("oil").setup()
            -- Ensure oil.nvim handles directory opening
            vim.api.nvim_create_autocmd("VimEnter", {
                callback = function()
                    local arg = vim.fn.argv(0)
                    if arg ~= "" and vim.fn.isdirectory(arg) == 1 then
                        vim.cmd("Oil " .. arg)
                    end
                end,
            })
        end,
    },
}
