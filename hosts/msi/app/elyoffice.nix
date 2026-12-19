{
  pkgs,
  inputs,
  ...
}: {
  environment.systemPackages = [
    inputs.elyoffice.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
