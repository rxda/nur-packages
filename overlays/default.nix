{
  default = final: prev: {
    bilibili-video-downloader = final.callPackage ../pkgs/bilibili-video-downloader { };
    chatgpt = final.callPackage ../pkgs/chatgpt { };
    deepseek-harness = final.callPackage ../pkgs/deepseek-harness { };
    sing-box-beta = final.callPackage ../pkgs/sing-box-beta { };
  };
}
