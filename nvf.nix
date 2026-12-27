{lib, ...}: {
  imports = [
  ];
  vim = {
    # Base Vim settings
    options = {
      # Basic
      matchtime = 2; # briefly jump to a matching bracket for 0.2s
      exrc = true; # use project specific vimrc
      # Inndent
      smartindent = true;
      softtabstop = 2;
      tabstop = 2;
      shiftwidth = 2;
      expandtab = true;
      autoindent = true;
      shiftround = true; # round indent to multiple of 'shiftwidth' for > and < command
      foldlevel = 99;
      foldlevelstart = 99;
      # Visual
      termguicolors = true;
      scrolloff = 10;
      sidescrolloff = 10;
      signcolumn = "yes";
      # Files
      autoread = true;
      autowrite = false;
      backup = false;
      writebackup = false;
      swapfile = false;
      undofile = true;
      updatetime = 300;
      ttimeoutlen = 0;
      # Behavior
      backspace = "indent,eol,start";
      autochdir = false;
      mouse = "a";
    };

    lineNumberMode = "relNumber";
    preventJunkFiles = true;
    searchCase = "smart";
    # End Vim settings

    autopairs.nvim-autopairs.enable = true;

    notes.todo-comments.enable = true;

    clipboard = {
      enable = true;
      registers = "unnamedplus";
    };
    luaConfigRC.osc52 = ''
      if vim.env.SSH_TTY then
        local osc52 = require("vim.ui.clipboard.osc52")
        vim.g.clipboard = {
          name = "OSC 52",
          copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
          paste = { ["+"] = osc52.paste("+"), ["*"] = osc52.paste("*") },
        }
      end
    '';

    utility = {
      outline.aerial-nvim.enable = true;
      mkdir.enable = true;
      nix-develop.enable = true;
      motion.leap.enable = true;
    };

    git = {
      enable = true;
      git-conflict.enable = false;
      gitsigns.enable = true;
    };

    spellcheck = {
      enable = lib.modules.mkForce false;
      ignoredFiletypes = [
        "toggleterm"
        "gitcommit"
      ];
    };

    telescope.enable = true;
    terminal.toggleterm = {
      enable = true;
      lazygit.enable = false;
    };
  };
}
