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
          chatgpt = nurPkgs.chatgpt;
          deepseek-harness = nurPkgs.deepseek-harness;
          fprinted = nurPkgs.fprinted;
          dbx = nurPkgs.dbx;
          libfprint = nurPkgs.libfprint;
          sing-box-beta = nurPkgs.sing-box-beta;
          workbuddy = nurPkgs.workbuddy;
        };

        checks = {
          dbx = nurPkgs.dbx;
          libfprint = nurPkgs.libfprint;
          workbuddy = nurPkgs.workbuddy;
        };

        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.nixfmt
          ];
        };

        formatter = pkgs.nixfmt;
      }
    );
}
