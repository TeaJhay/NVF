{
  pkgs ? import <nixpkgs> {},
  extraPkgs ? [],
  inputs ? import ./.tack,
}:
pkgs.buildEnv {
  name = "nvf-shell-tools";
  pathsToLink = ["/bin"];
  paths = with pkgs;
    [
      deno
      nixfmt
      treefmt
      lefthook
      deadnix
      statix
      typos
      inputs.nib.packages.x86_64-linux.default
      alejandra
      rustc
    ]
    ++ extraPkgs;
}
