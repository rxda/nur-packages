{
  description = "Personal NUR repository";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
          };
        };
        nurPkgs = import ./default.nix { inherit pkgs; };
      in
      {
        packages = {
          bilibili-video-downloader = nurPkgs.bilibili-video-downloader;
          cc-switch = nurPkgs.cc-switch;
          fprintd = nurPkgs.fprintd;
          dbx = nurPkgs.dbx;
          deepseek-harness = nurPkgs.deepseek-harness;
          libfprint = nurPkgs.libfprint;
          orca = nurPkgs.orca;
          sing-box-beta = nurPkgs.sing-box-beta;
          winc = nurPkgs.winc;
          workbuddy = nurPkgs.workbuddy;
        };

        checks = {
          cc-switch = nurPkgs.cc-switch;
          dbx = nurPkgs.dbx;
          deepseek-harness = nurPkgs.deepseek-harness;
          libfprint = nurPkgs.libfprint;
          winc = nurPkgs.winc;
          workbuddy = nurPkgs.workbuddy;
        };

        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.nixfmt
            pkgs.nix-update
          ];
        };

        formatter = pkgs.nixfmt;
      }
    );
}
