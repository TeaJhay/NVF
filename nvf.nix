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

    luaConfigRC.osc52-ssh = ''
      vim.api.nvim_create_autocmd("UIEnter", {
        callback = function()
          local function copy(lines)
            local text = table.concat(lines, "\n")
            local b64 = vim.base64.encode(text)
            local seq = string.format("\027]52;c;%s\a", b64)
            local tty = io.open("/dev/tty", "w")
            if tty then
              tty:write(seq)
              tty:flush()
              tty:close()
            end
          end

          vim.g.clipboard = {
            name = "OSC 52 TTY",
            copy = {
              ["+"] = copy,
              ["*"] = copy,
            },
            paste = {
              ["+"] = function() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end,
              ["*"] = function() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end,
            },
          }
        end,
      })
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
