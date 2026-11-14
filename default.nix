{
  pkgs ? import <nixpkgs> { },
}:

let
  callPackage = pkgs.callPackage;
in
{
  lib = import ./lib { inherit pkgs; };
  modules = import ./modules;
  overlays = import ./overlays;

  bilibili-video-downloader = callPackage ./pkgs/bilibili-video-downloader { };
  chatgpt = callPackage ./pkgs/chatgpt { };
  deepseek-harness = callPackage ./pkgs/deepseek-harness { };
  mimo-code = callPackage ./pkgs/mimo-code { };
  openidea = callPackage ./pkgs/openidea { };
  sing-box-beta = callPackage ./pkgs/sing-box-beta { };
  workbuddy = callPackage ./pkgs/workbuddy { };
}
