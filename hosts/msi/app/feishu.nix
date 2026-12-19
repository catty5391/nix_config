{pkgs, ...}: {
  environment.systemPackages = [
    pkgs.feishu
  ];
}
