{config, ...}: let
  proxy = config.networking.proxy;
  # NixOS 已为登录会话和 nix-daemon 设置小写变量，兼容只读取大写变量的下载工具。
  proxyEnv = {
    HTTP_PROXY = proxy.httpProxy;
    HTTPS_PROXY = proxy.httpsProxy;
    NO_PROXY = proxy.noProxy;
  };
in {
  networking.proxy = {
    default = "http://127.0.0.1:7890";
    noProxy = "localhost,127.0.0.1,::1,192.168.5.155,.local,seu.edu.cn,.seu.edu.cn";
  };

  environment.sessionVariables = proxyEnv;
  systemd.services.nix-daemon.environment = proxyEnv;
}
