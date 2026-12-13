{ lib, options, pkgs, ... }:

let
  alabasterNvim = pkgs.vimUtils.buildVimPlugin {
    pname = "alabaster-nvim";
    version = "1";
    src = pkgs.runCommand "alabaster-nvim-source" { } ''
      mkdir -p "$out/colors"
      cp ${./nvim-alabaster.lua} "$out/colors/alabaster.lua"
    '';
  };
in
{
  home.packages = with pkgs; [ fd jq ripgrep ];
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    flags = [ "--disable-up-arrow" ];
  };
  programs.btop = {
    enable = true;
    settings = {
      proc_aggregate = true;
      proc_tree_auto_collapse = 1;
    };
  };
  programs.direnv = {
    enable = true;
    enableFishIntegration = true;
  };
  programs.fish = {
    enable = true;
    functions.fish_greeting = "";
    functions.fish_vcs_prompt = "";
    interactiveShellInit = ''
      fish_add_path -gm "$HOME/.local/bin" "$HOME/bin"
    '';
    shellInitLast = ''
      test -f "$HOME/.config/fish/local.fish"; and source "$HOME/.config/fish/local.fish"
    '';
  };
  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  } // lib.optionalAttrs (lib.hasAttrByPath [ "programs" "fzf" "historyWidget" ] options) {
    historyWidget.command = "";
  };
  programs.gh = {
    enable = true;
    gitCredentialHelper = {
      enable = true;
      hosts = [ "https://github.com" "https://gist.github.com" ];
    };
  };
  programs.git = {
    enable = true;
    ignores = [ ".DS_Store" ".git/" ".direnv/" ];
    settings.init.defaultBranch = "main";
  };
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    plugins = with pkgs.vimPlugins; [
      alabasterNvim
      fzf-lua
      snacks-nvim
      vim-surround
      (nvim-treesitter.withPlugins (p: with p; [
        bash html javascript json lua markdown nix python ruby tsx typescript vim vimdoc yaml
      ]))
    ];
    initLua = builtins.readFile ./nvim.lua;
  };
  programs.yazi.enable = true;
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  xdg.configFile."zed/settings.json".source = ./zed-settings.json;
  xdg.configFile."zed/keymap.json".source = ./zed-keymap.json;
  xdg.configFile."zed/themes/soft.json".source = ./zed-soft.json;
}
