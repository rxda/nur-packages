{
  pkgs ? import <nixpkgs> { },
}:

let
  callPackage = pkgs.callPackage;
  libfprint = callPackage ./pkgs/libfprint { };
in
{
  lib = import ./lib { inherit pkgs; };
  inherit libfprint;
  fprintd = callPackage ./pkgs/fprintd { inherit libfprint; };
  modules = import ./modules;
  overlays = import ./overlays;

  bilibili-video-downloader = callPackage ./pkgs/bilibili-video-downloader { };
  cc-switch = callPackage ./pkgs/cc-switch { };
  dbx = callPackage ./pkgs/dbx { };
  deepseek-harness = callPackage ./pkgs/deepseek-harness { };
  orca = callPackage ./pkgs/orca { };
  sing-box-beta = callPackage ./pkgs/sing-box-beta { };
  winc = callPackage ./pkgs/winc { };
  workbuddy = callPackage ./pkgs/workbuddy { };
}
