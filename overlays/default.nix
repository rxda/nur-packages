{
  default = final: prev: {
    bilibili-video-downloader = final.callPackage ../pkgs/bilibili-video-downloader { };
    sing-box-beta = final.callPackage ../pkgs/sing-box-beta { };
  };
}
