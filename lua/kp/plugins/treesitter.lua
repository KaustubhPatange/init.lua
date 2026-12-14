return {
  {
    "nvim-treesitter/nvim-treesitter",
    dependencies = {
      "windwp/nvim-ts-autotag",
      "numToStr/Comment.nvim",
      "nvim-treesitter/playground",
      "nvim-treesitter/nvim-treesitter-refactor",
      "folke/ts-comments.nvim",
      "nvim-treesitter/nvim-treesitter-context",
      { "nvim-treesitter/nvim-treesitter-textobjects", branch = "master" }
    },
    cmd = {
      "TSBufDisable",
      "TSBufEnable",
      "TSBufToggle",
      "TSDisable",
      "TSEnable",
      "TSToggle",
      "TSInstall",
      "TSInstallInfo",
      "TSInstallSync",
      "TSModuleInfo",
      "TSUninstall",
      "TSUpdate",
      "TSUpdateSync",
    },
    build = ":TSUpdate",
    lazy = false,
    config = function() require "kp.plugins.config.treesitter" end,
  },
}
