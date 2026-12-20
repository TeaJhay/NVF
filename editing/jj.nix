{pkgs, ...}: let
  localPlugins = import ../vimPlugins.nix {inherit pkgs;};
in {
  vim = {
    extraPlugins = {
      # Becomes the default theme
      jj = {
        package = localPlugins.jj-nvim;
        setup =
          # lua
          ''
            local jj = require("jj")
            jj.setup({
              terminal = {
                cursor_render_delay = 10, -- Adjust if cursor position isn't restoring correctly
              },
              diff = {
                backend = "codediff",
              },
              cmd = {
                describe = {
                  editor = {
                    type = "buffer",
                    keymaps = {
                      close = { "q", "<Esc>", "<C-c>" }, -- Enable <Esc> in the editor
                    },
                  },
                },
                bookmark = {
                  prefix = "feat/",
                },
                resolve_strategies = {
                  {
                    name = "Meld",
                    args = { "--tool", "meld" },
                    external = true,
                  },
                  {
                    name = "Mergiraf",
                    args = { "--tool", "mergiraf" },
                    external = true,
                  },
                },
                keymaps = {
                  log = {
                    edit = "<CR>",
                    describe = "d",
                    diff = "<S-d>",
                    abandon = "<S-a>",
                    fetch = "<S-f>",
                    resolve = "gr", -- Resolve conflicts for revision under cursor
                  },
                  status = {
                    open_file = "<CR>",
                    restore_file = "<S-x>",
                  },
                  close = { "q", "<Esc>" },
                },
              },
              highlights = {
                editor = {
                  -- Customize colors if desired
                  modified = { fg = "#89ddff" },
                },
              },
            })
          '';
      };
    };
    luaConfigRC.keymaps =
      # lua
      ''
        local cmd = require("jj.cmd")
        vim.keymap.set("n", "<leader>jdd", cmd.describe, { desc = "JJ describe" })
        vim.keymap.set("n", "<leader>jl", cmd.log, { desc = "JJ log" })
        vim.keymap.set("n", "<leader>je", cmd.edit, { desc = "JJ edit" })
        vim.keymap.set("n", "<leader>jn", cmd.new, { desc = "JJ new" })
        vim.keymap.set("n", "<leader>js", cmd.status, { desc = "JJ status" })
        vim.keymap.set("n", "<leader>jq", cmd.squash, { desc = "JJ squash" })
        vim.keymap.set("n", "<leader>ju", cmd.undo, { desc = "JJ undo" })
        vim.keymap.set("n", "<leader>jy", cmd.redo, { desc = "JJ redo" })
        vim.keymap.set("n", "<leader>jr", cmd.rebase, { desc = "JJ rebase" })
        vim.keymap.set("n", "<leader>jbc", cmd.bookmark_create, { desc = "JJ bookmark create" })
        vim.keymap.set("n", "<leader>jbd", cmd.bookmark_delete, { desc = "JJ bookmark delete" })
        vim.keymap.set("n", "<leader>jbm", cmd.bookmark_move, { desc = "JJ bookmark move" })
        vim.keymap.set("n", "<leader>jba", "<cmd>silent !jj bookmark advance<CR>", { desc = "JJ bookmark advance" })
        vim.keymap.set("n", "<leader>jts", cmd.tag_set, { desc = "JJ tag set" })
        vim.keymap.set("n", "<leader>jtd", cmd.tag_delete, { desc = "JJ tag delete" })
        vim.keymap.set("n", "<leader>jtp", cmd.tag_push, { desc = "JJ tag push" })
        vim.keymap.set("n", "<leader>ja", cmd.abandon, { desc = "JJ abandon" })
        vim.keymap.set("n", "<leader>jf", cmd.fetch, { desc = "JJ fetch" })
        vim.keymap.set("n", "<leader>jpp", cmd.push, { desc = "JJ push" })
        vim.keymap.set("n", "<leader>jpa", function()
          cmd.push({ remote = "origin" })
        end, { desc = "JJ push all to origin" })
        vim.keymap.set("n", "<leader>jpr", cmd.open_pr, { desc = "JJ open PR from bookmark in current revision or parent" })
        vim.keymap.set("n", "<leader>jpl", function()
          cmd.open_pr({ list_bookmarks = true })
        end, { desc = "JJ open PR listing available bookmarks" })

        -- Diff commands
        local diff = require("jj.diff")
        vim.keymap.set("n", "<leader>jdf", function()
          diff.open_vdiff()
        end, { desc = "JJ diff current buffer" })
        vim.keymap.set("n", "<leader>jdF", function()
          diff.open_hdiff()
        end, { desc = "JJ hdiff current buffer" })

        -- Pickers
        local picker = require("jj.picker")
        vim.keymap.set("n", "<leader>jy", function()
          picker.status()
        end, { desc = "JJ Picker status" })
        vim.keymap.set("n", "<leader>jgh", function()
          picker.file_history()
        end, { desc = "JJ Picker history" })
        vim.keymap.set("n", "<leader>jgc", function()
          picker.conflict()
        end, { desc = "JJ Picker conflicts" })
        vim.keymap.set("n", "<leader>jgs", function()
          picker.conflict_sections()
        end, { desc = "JJ Picker conflict sections" })

        -- Some functions like `log` can take parameters
        vim.keymap.set("n", "<leader>jL", function()
          cmd.log({
            revisions = "'all()'", -- equivalent to jj log -r ::
          })
        end, { desc = "JJ log all" })

        -- This is an alias i use for moving bookmarks its so good
        vim.keymap.set("n", "<leader>jtt", function()
          cmd.j("tug")
          cmd.log({})
        end, { desc = "JJ tug" })

        vim.keymap.set("n", "<leader>jj", function()
          local buf = vim.api.nvim_create_buf(false, true)
          local width = math.floor(vim.o.columns * 0.9)
          local height = math.floor(vim.o.lines * 0.9)

          local win = vim.api.nvim_open_win(buf, true, {
            relative = "editor",
            width = width,
            height = height,
            col = math.floor((vim.o.columns - width) / 2),
            row = math.floor((vim.o.lines - height) / 2),
            style = "minimal",
            border = "rounded",
            title = " jjui ",
            title_pos = "center",
          })

          -- Find the jj repo root so it works from nested subdirectories
          local root = vim.fs.root(0, ".jj") or vim.fn.getcwd()

          vim.fn.jobstart({ "jjui" }, {
            cwd = root,
            term = true,
            on_exit = function()
              if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
              end
              if vim.api.nvim_buf_is_valid(buf) then
                vim.api.nvim_buf_delete(buf, { force = true })
              end
            end,
          })

          vim.cmd("startinsert")
        end, { desc = "Open jjui" })
      '';
  };
}
