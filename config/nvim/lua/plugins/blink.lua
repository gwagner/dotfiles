local function is_in_obsidian_project()
  local current_file = vim.api.nvim_buf_get_name(0)
  if current_file == "" then
    return false
  end
  -- Get the directory of the current file
  local current_dir = vim.fn.fnamemodify(current_file, ":p:h")
  -- Search upward for a directory named ".obsidian"
  local obsidian_marker = vim.fn.finddir(".obsidian", current_dir .. ";")
  return obsidian_marker ~= ""
end


return {
  'saghen/blink.cmp',
  -- optional: provides snippets for the snippet source
  dependencies = {
    "rafamadriz/friendly-snippets",
    "xzbdmw/colorful-menu.nvim",
    "MahanRahmati/blink-nerdfont.nvim",
    "folke/lazydev.nvim",
    "Kaiser-Yang/blink-cmp-dictionary",
    {
      "saghen/blink.compat",
      opts = {},
    },
  },

  -- use a release tag to download pre-built binaries
  version = 'v1.10.2',
  -- AND/OR build from source, requires nightly: https://rust-lang.github.io/rustup/concepts/channels.html#working-with-nightly-rust
  -- build = 'cargo build --release',
  -- If you use nix, you can build from source using latest nightly rust with:
  -- build = 'nix run .#build-plugin',


  opts = {
    -- 'default' for mappings similar to built-in completion
    -- 'super-tab' for mappings similar to vscode (tab to accept, arrow keys to navigate)
    -- 'enter' for mappings similar to 'super-tab' but with 'enter' to accept
    -- See the full "keymap" documentation for information on defining your own keymap.
    keymap = {
      preset = "default",
      ['<CR>'] = { "select_and_accept", "fallback" },
      ['<Tab>'] = { 'select_next', "snippet_forward", "fallback" },
      ['<S-Tab>'] = { 'select_prev', "snippet_backward", "fallback" },
      ['<C-e>'] = { 'cancel', 'fallback' },
      ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation', 'fallback' },

      -- Preserve custom insert-mode navigation
      ["<C-k>"] = false,
      ["<C-b>"] = false,
    },

    appearance = {
      -- Sets the fallback highlight groups to nvim-cmp's highlight groups
      -- Useful for when your theme doesn't support blink.cmp
      -- Will be removed in a future release
      use_nvim_cmp_as_default = false,

      -- Set to 'mono' for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono'
    },
    cmdline = {
      enabled = false,
    },
    completion = {
      list = { selection = { preselect = false, auto_insert = false } },
      -- Show documentation when selecting a completion item
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 200
      },

      -- Display a preview of the selected item on the current line
      ghost_text = { enabled = true },

      trigger = {
        prefetch_on_insert = false,
      },

      menu = {
        draw = {
          -- We don't need label_description now because label and label_description are already
          -- combined together in label by colorful-menu.nvim.
          columns = { { "kind_icon" }, { "label", gap = 1 } },
          components = {
            label = {
              text = function(ctx)
                return require("colorful-menu").blink_components_text(ctx)
              end,
              highlight = function(ctx)
                return require("colorful-menu").blink_components_highlight(ctx)
              end,
            },
          },
        },
      },
    },

    -- Default list of enabled providers defined so that you can extend it
    -- elsewhere in your config, without redefining it, due to `opts_extend`
    sources = {
      default = function()
        local ft = vim.bo.filetype

        -- Neovim configuration development
        if ft == "lua" then
          return {
            "lazydev",
            "lsp",
            "path",
            "snippets",
            "buffer",
          }
        end

        -- Markdown and Obsidian
        if ft == "markdown" then
          if is_in_obsidian_project() then
            return {
              "obsidian",
              "obsidian_new",
              "obsidian_tags",
              "nerdfont",
              "dictionary",
              "buffer",
            }
          end

          return {
            "lsp",
            "path",
            "dictionary",
            "buffer",
            "nerdfont",
          }
        end

        -- Limit autocomplete inside code comments
        local success, node = pcall(vim.treesitter.get_node)

        if success and node then
          local comment_types = {
            "comment",
            "line_comment",
            "block_comment",
          }

          if vim.tbl_contains(comment_types, node:type()) then
            return { "buffer" }
          end
        end

        -- Default programming language completion
        return {
          "lsp",
          "path",
          "snippets",
          "buffer",
          "nerdfont",
        }
      end,
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
        dictionary = {
          module = "blink-cmp-dictionary",
          name = "Dict",
          min_keyword_length = 3,
          opts = {
            dictionary_files = {
              "/usr/share/dict/words",
            },
          },
        },
        obsidian = {
          name = "obsidian",
          module = "blink.compat.source",
        },
        obsidian_new = {
          name = "obsidian_new",
          module = "blink.compat.source",
        },
        obsidian_tags = {
          name = "obsidian_tags",
          module = "blink.compat.source",
        },
        nerdfont = {
          module = "blink-nerdfont",
          name = "nerdfont",
          score_offset = 15,        -- Tune by preference
          opts = { insert = true }, -- Insert nerdfont icon (default) or complete its name
        },
      },
    },
    signature = { enabled = true },

    snippets = {
      preset = "default",
    },
  },

}
