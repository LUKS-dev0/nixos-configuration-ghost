{
  pkgs,
  inputs,
  config,
  lib,
  ...
}: let
  cfg = config.modules.terminal.nixvim;

  # Monochrome theme
  # (~/Documents/cheatsheets/colors.md) — see umbra.vim for slot comments
  umbra = pkgs.vimUtils.buildVimPlugin {
    pname = "umbra";
    version = "2026-10-28";
    src = pkgs.writeTextDir "colors/umbra.vim" (builtins.readFile ../../../resources/nixvim/umbra.vim);
  };
in {
  options.modules.terminal.nixvim = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable NixVim";
    };
  };

  imports = [inputs.nixvim.homeModules.nixvim];

  config = lib.mkIf cfg.enable {
    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;

      globals = {
        mapleader = " ";
        maplocalleader = "";
      };

      opts = {
        mouse = "a";
        termguicolors = true;
        scrolloff = 12;
        signcolumn = "yes";
        cursorline = true;

        # Undo & Backup
        backup = false;
        swapfile = false;
        undofile = true;

        # Auto-Save
        autowrite = true;
        autowriteall = true;

        # Search
        ignorecase = true;
        smartcase = true;

        # Clipboard (Wayland integration via wl-clipboard)
        clipboard = "unnamedplus";

        # Auto-indentation + Tab as 2 spaces
        tabstop = 2;
        shiftwidth = 2;
        softtabstop = 2;
        expandtab = true;
      };

      # Extra CLI tools for LSPs and Formatters
      extraPackages = with pkgs; [
        ripgrep
        alejandra
        stylua
        black
        shfmt
        prettier
        clang-tools
        gotools
        csharpier
        google-java-format
        yamlfmt
      ];

      # Setting up custom plugins & themes
      extraPlugins = [umbra];

      extraConfigLua = ''
        -- Colorscheme
        vim.cmd("colorscheme umbra")
        vim.cmd("set number relativenumber")

        -- Relative and absolute number line switching
        vim.api.nvim_create_augroup("numbertoggle", { clear = true })
           vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "WinEnter" }, {
             group = "numbertoggle",
             callback = function()
               if vim.o.number and vim.api.nvim_get_mode().mode ~= "i" then
                 vim.opt.relativenumber = true
               end
             end,
           })
           vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "WinLeave" }, {
             group = "numbertoggle",
             callback = function()
               if vim.o.number then
                 vim.opt.relativenumber = false
               end
             end,
           })

        -- Setting the title of NVIM
        vim.opt.title = true;
        vim.opt.titlestring = "nvim"
      '';

      plugins = {
        # Treesitter
        treesitter = {
          enable = true;
          indent.enable = true;
          highlight.enable = true;
        };

        # LSP
        lsp = {
          enable = true;

          keymaps = {
            silent = true;
            diagnostic = {
              "<leader>j" = "goto_next";
              "<leader>k" = "goto_prev";
            };
            lspBuf = {
              "gd" = "definition";
              "gD" = "references";
              "gi" = "implementation";
              "gt" = "type_definition";
              "K" = "hover";
              "<leader>ca" = "code_action";
              "<leader>rn" = "rename";
            };
          };
          servers = {
            bashls.enable = true;
            jsonls.enable = true;
            lua_ls.enable = true;
            marksman.enable = true;
            nixd.enable = true;
            taplo.enable = true;
            vimls.enable = true;
            lemminx.enable = true;
            yamlls.enable = true;
            clangd.enable = true;
            gopls.enable = true;
            omnisharp.enable = true;
            html.enable = true;
            cssls.enable = true;
            jdtls.enable = true;
            ts_ls.enable = true;
            pyright.enable = true;
          };
        };

        # Autocompletion
        cmp = {
          enable = true;
          settings = {
            sources = [
              {name = "nvim_lsp";}
              {name = "path";}
              {name = "buffer";}
              {name = "luasnip";}
            ];

            completion = {completeopt = "menu,menuone,noinsert";};

            mapping = {
              "<Tab>" = "cmp.mapping.select_next_item()";
              "<S-Tab>" = "cmp.mapping.select_prev_item()";
              "<CR>" = "cmp.mapping.confirm({ select = true })";
            };

            snippet.expand = ''
              function(args)
                require('luasnip').lsp_expand(args.body)
              end
            '';
          };
        };

        # Automatic code formatting
        conform-nvim = {
          enable = true;

          settings = {
            formatters_by_ft = {
              bash = ["shfmt"];
              sh = ["shfmt"];
              json = ["prettier"];
              jsonc = ["prettier"];
              lua = ["stylua"];
              markdown = ["prettier"];
              nix = ["alejandra"];
              toml = ["taplo"];
              xml = ["prettier"];
              yaml = ["yamlfmt"];
              c = ["clang-format"];
              cpp = ["clang-format"];
              go = ["goimports"];
              cs = ["csharpier"];
              html = ["prettier"];
              css = ["prettier"];
              scss = ["prettier"];
              java = ["google-java-format"];
              javascript = ["prettier"];
              typescript = ["prettier"];
              javascriptreact = ["prettier"];
              typescriptreact = ["prettier"];
              python = ["black"];
              "_" = ["squeeze_blanks" "trim_whitespace"];
            };

            # --- CHANGES MADE HERE ---
            # Replaced static table with a Lua function to read the variables
            format_on_save = {
              __raw = ''
                function(bufnr)
                  if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                    return
                  end
                  return { timeout_ms = 500, lsp_fallback = true }
                end
              '';
            };
          };
        };

        # Lualine
        lualine = {
          enable = true;
          settings = {
            options = {
              theme = "auto";
              component_separators = {
                left = " │ ";
                right = " │ ";
              };
              component_spacing = 1;
              section_separators = {
                left = "";
                right = "";
              };
            };
            sections = {
              lualine_a = ["mode"];
              lualine_b = ["branch" "diff"];
              lualine_c = [
                {
                  __unkeyed-1 = "filename";
                  path = 1;
                }
                "filetype"
              ];
              lualine_x = ["selectioncount" "searchcount" "diagnostics"];
              lualine_y = ["lsp_status"];
              lualine_z = ["location"];
            };
          };
        };

        # Visuals & Tools
        gitsigns.enable = true;
        web-devicons.enable = true;
        todo-comments.enable = true;
        which-key.enable = true;
        trouble.enable = true;
        telescope.enable = true;
        lazygit.enable = true;
        neo-tree.enable = true;
        luasnip.enable = true;
        nvim-autopairs.enable = true;
        nvim-surround.enable = true;
      };

      userCommands = {
        FormatDisable = {
          bang = true; # Allows running :FormatDisable! for buffer-only disable
          command.__raw = ''
            function(args)
              if args.bang then
                vim.b.disable_autoformat = true
                vim.notify("Autoformat disabled for current buffer")
              else
                vim.g.disable_autoformat = true
                vim.notify("Autoformat disabled globally")
              end
            end
          '';
        };
        FormatEnable = {
          command.__raw = ''
            function()
              vim.b.disable_autoformat = false
              vim.g.disable_autoformat = false
              vim.notify("Autoformat enabled")
            end
          '';
        };
      };

      # Keymaps correctly nested under programs.nixvim
      keymaps = [
        # --- NEW TOGGLE KEYMAP ---
        {
          mode = "n";
          key = "<leader>uf";
          action = "<cmd>lua if vim.g.disable_autoformat or vim.b.disable_autoformat then vim.cmd('FormatEnable') else vim.cmd('FormatDisable') end<CR>";
          options = {desc = "Toggle Format on Save";};
        }

        # Opening plugins
        {
          mode = "n";
          key = "<C-e>";
          action = "<cmd>Neotree<CR>";
          options = {desc = "Opens Neotree";};
        }
        {
          mode = "n";
          key = "<leader>lg";
          action = "<cmd>LazyGit<CR>";
          options = {desc = "Opens LazyGit";};
        }

        # Formatting files
        {
          mode = "n";
          key = "<leader>f";
          action.__raw = ''
            function()
              require("conform").format({
                async = true,
                lsp_fallback = true,
              })
            end
          '';
          options = {
            silent = true;
            desc = "Format buffer";
          };
        }

        # Telescope
        {
          mode = "n";
          key = "<leader>tf";
          action = "<cmd>Telescope find_files<CR>";
          options = {desc = "Find files";};
        }
        {
          mode = "n";
          key = "<leader>tg";
          action = "<cmd>Telescope live_grep<CR>";
          options = {desc = "Live grep (search project)";};
        }
        {
          mode = "n";
          key = "<leader>to";
          action = "<cmd>Telescope oldfiles<CR>";
          options = {desc = "Find recent files";};
        }
        {
          mode = "n";
          key = "<leader>td";
          action = "<cmd>Telescope diagnostics<CR>";
          options = {desc = "Workspace diagnostics";};
        }
        {
          mode = "n";
          key = "<leader>tt";
          action = "<cmd>Telescope help_tags<CR>";
          options = {desc = "Search help";};
        }
        {
          mode = "n";
          key = "<leader>tk";
          action = "<cmd>Telescope keymaps<CR>";
          options = {desc = "Search keymaps";};
        }

        # Quicker moving between windows
        {
          mode = "n";
          key = "<C-h>";
          action = "<C-w>h";
          options = {desc = "Go to the left window";};
        }
        {
          mode = "n";
          key = "<C-l>";
          action = "<C-w>l";
          options = {desc = "Go to the right window";};
        }
        {
          mode = "n";
          key = "<C-j>";
          action = "<C-w>j"; # <- Also fixed a small bug here (it was <C-w>h before)
          options = {desc = "Go to the window downward";};
        }
        {
          mode = "n";
          key = "<C-k>";
          action = "<C-w>k";
          options = {desc = "Go to the window upwards";};
        }
      ];
    };
  };
}
