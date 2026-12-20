{pkgs, ...}: let
  inputs = import ../.tack;
in {
  vim = {
    extraPackages = [
      pkgs.alejandra
      inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    languages.nix = {
      enable = true;
      lsp = {
        enable = true;
        servers = ["nil"];
      };
      extraDiagnostics = {
        enable = true;
        types = ["statix"];
      };
      format = {
        enable = true;
        type = ["alejandra"];
      };
    };

    # outside languages.nix, on the global lsp servers set
    lsp.servers.nil.settings.nil.nix.flake.autoEvalInputs = true;

    luaConfigRC.nib = ''
      vim.lsp.config('nib', {
        cmd = { 'nib', 'lsp' },
        filetypes = { 'nix' },
        root_markers = { 'nib.toml', 'flake.nix', '.git' },
        capabilities = { general = { positionEncodings = { 'utf-16' } } },
      })
      vim.lsp.enable('nib')
    '';

    ui.smartcolumn.setupOpts.custom_colorcolumn.nix = ["110"];
  };
}
