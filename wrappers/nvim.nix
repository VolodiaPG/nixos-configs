# Neovim with its plugins, language servers and formatters. The configuration is
# in dotfiles/config/nvim.
{
  config,
  wlib,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    wlib.wrapperModules.neovim
    ./portable.nix
  ];

  settings = {
    # The default is ~/.config/nvim.
    config_directory = lib.mkIf config.portable ../dotfiles/config/nvim;
    aliases = [
      "vi"
      "vim"
    ];
  };

  # No plugin here is written in Python, JavaScript or Ruby.
  hosts = lib.genAttrs [ "node" "python3" "ruby" ] (_: {
    nvim-host.enable = false;
  });

  specs = {
    # lze loads the lazy plugins below when they are needed.
    lze = pkgs.vimPlugins.lze;

    plugins = {
      lazy = true;
      pluginDeps = "lazy";
      data = with pkgs.vimPlugins; [
        # Theme, status line, key hints
        catppuccin-nvim
        indent-blankline-nvim
        nvim-web-devicons
        staline-nvim
        which-key-nvim

        # Languages
        blink-cmp
        conform-nvim
        nvim-lspconfig
        nvim-treesitter-context
        nvim-treesitter-textobjects
        (nvim-treesitter.withPlugins (
          grammars: with grammars; [
            bash
            css
            csv
            diff
            dockerfile
            editorconfig
            git_config
            git_rebase
            gitattributes
            gitcommit
            gitignore
            go
            gomod
            gosum
            gotmpl
            gowork
            hcl
            helm
            html
            ini
            jinja
            jq
            json
            just
            lua
            make
            markdown
            markdown_inline
            nginx
            nix
            promql
            python
            query
            regex
            requirements
            sql
            ssh_config
            terraform
            tmux
            toml
            vim
            vimdoc
            yaml
            zsh
          ]
        ))

        # Search
        plenary-nvim
        telescope-fzf-native-nvim
        telescope-live-grep-args-nvim
        telescope-nvim
        telescope-ui-select-nvim

        # Git
        gitsigns-nvim
        lazygit-nvim

        # Editing
        harpoon2
        nvim-surround
        treesj
        trouble-nvim
        vim-sleuth
        vim-tmux-navigator
      ];
    };
  };

  # Suffixed to PATH, so a project's own version (devenv, a virtualenv) wins.
  # Two large ones are not here, but modules/home/dev.nix installs them: `go`,
  # which gopls needs, and nixd (1.2 GB on macOS).
  runtimePkgs = [
    # Language servers (lua/plugins/lsp.lua)
    pkgs.bash-language-server
    pkgs.dockerfile-language-server
    pkgs.gopls
    pkgs.helm-ls
    pkgs.lua-language-server
    pkgs.ruff
    pkgs.terraform-ls
    pkgs.ty
    pkgs.yaml-language-server

    # Formatters (lua/plugins/format.lua)
    pkgs.nixfmt
    pkgs.prettierd
    pkgs.shfmt
    pkgs.stylua

    # Programs that the servers and plugins call
    pkgs.fd
    pkgs.gitMinimal
    pkgs.lazygit
    pkgs.ripgrep
  ];
}
