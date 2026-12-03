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
  fprinted = callPackage ./pkgs/fprinted { inherit libfprint; };
  modules = import ./modules;
  overlays = import ./overlays;

  bilibili-video-downloader = callPackage ./pkgs/bilibili-video-downloader { };
  chatgpt = callPackage ./pkgs/chatgpt { };
  deepseek-harness = callPackage ./pkgs/deepseek-harness { };
  dbx = callPackage ./pkgs/dbx { };
  sing-box-beta = callPackage ./pkgs/sing-box-beta { };
  workbuddy = callPackage ./pkgs/workbuddy { };
}
