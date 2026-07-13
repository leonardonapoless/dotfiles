return {
    "folke/snacks.nvim",
    opts = {
        picker = { enabled = true },
    },
    keys = {
        { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
        { "<leader>fl", function() Snacks.picker.grep() end, desc = "Live grep" },
        { "<leader>fm", function() Snacks.picker.marks() end, desc = "Marks" },
        { "<leader>fr", function() Snacks.picker.registers() end, desc = "Registers" },
        { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
        { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Git branches" },
        { "<leader>gc", function() Snacks.picker.git_log() end, desc = "Git commits" },
        { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status" },
        { "<leader>fh", function() Snacks.picker.lines() end, desc = "Buffer lines" },
    }
}
