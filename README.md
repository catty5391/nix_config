# NixOS 配置

这是一个适合公开托管的多主机 Flake。目前包含 `nas-linux`：NixOS 26.05、Niri、Noctalia、Home Manager 与模块化 Nixvim。

## 目录

```text
flake.nix                 # 输入、主机装配和 Home Manager 装配
hosts/nas-linux/          # 仅属于当前 NAS 的硬件、磁盘和网络配置
modules/nixos/            # 可复用的系统模块与服务
home/knight/              # knight 的桌面和应用配置
```

## 更新当前 NAS

在本仓库根目录执行，构建阶段使用当前用户的 Nix 缓存：

```bash
nixos-rebuild switch --sudo --flake .#nas-linux
```

### Nix 下载代理

`nas-linux` 和 `msi` 共用 `modules/nixos/proxy.nix`。构建前请确保本机的 HTTP 代理
`http://127.0.0.1:7890` 正在运行。修改 `networking.proxy.default` 即可同步调整
登录会话和 `nix-daemon` 的 HTTP、HTTPS 代理。用 `systemctl show nix-daemon -p Environment` 检查生效值。

系统优先用中科大镜像，未命中时可用官方缓存。接受 Flake 缓存设置后还会追加
`nix-community` 和 `cook-nixvim` 两个 Cachix 缓存。

## 部署新机器

1. 复制 `hosts/nas-linux` 为一个新目录，例如 `hosts/laptop`。
2. 在新机器生成硬件配置，并替换新目录里的 `hardware-configuration.nix`。
3. 修改该主机的磁盘、CPU/GPU、显示器、代理和开放端口。
4. 在 `flake.nix` 的 `nixosConfigurations` 中增加新主机。
5. 安装或切换：

```bash
sudo nixos-rebuild switch --flake .#laptop
```

全新安装环境中使用 `nixos-install --flake .#laptop`。

## Shell 目录跳转

共享的 `modules/nixos/zsh.nix` 通过 NixOS 的 `programs.zoxide` 初始化 Zsh，适用于 `msi` 和 `nas-linux`。
重建对应主机后打开新终端，或执行 `exec zsh`。先用 `cd` 访问目录，zoxide 会自动记录：

- `z nix_config`：按关键词跳到已记录的目录。
- `z nix config`：用多个关键词匹配路径。
- `zi`：通过已有的 fzf 交互选择目录。
- `z -`：返回上一个目录。

保留原生 `cd`；各用户的访问记录独立保存。

## 终端配色

Kitty、Alacritty 和 Ghostty 通过 Home Manager 的 `catppuccin` 模块使用 Mocha，
配置位于 `home/knight/terminal/`。Starship 在 `modules/nixos/zsh.nix` 中读取
已锁定的 Catppuccin 官方调色板，保留现有提示符布局；Home Manager 复用相同设置，
Zsh 仍仅由 NixOS 初始化一次。Noctalia 的终端主题模板已禁用。

在本仓库目录执行以下命令应用到 MSI，然后重新打开终端：

```bash
sudo nixos-rebuild switch --flake .#msi
```

NAS 使用 `.#nas-linux`。修改配色请编辑 Nix 文件，生成的 `~/.config/starship.toml`
及终端配置由 Home Manager 管理。

## 凭据与脱敏策略

仓库不保存密码哈希、SSH 公钥、SSH 私钥、订阅文件或令牌。

- 系统账户使用 NixOS 的可变密码状态，安装后运行 `passwd` 和 `passwd knight`。
- SSH 公钥放到目标账户的 `~/.ssh/authorized_keys`，不要写入公开 Nix 文件。
- GitHub 私钥保持在 `~/.ssh/github`，仓库只声明 SSH 客户端如何引用它。
- `secrets/`、`private/`、私钥扩展名和 Nix 构建结果都已加入 `.gitignore`。

## 仅本机服务

### Telegram 115 转存与 OpenList

Bot 和管理面板使用 Docker Compose 独立部署。项目位于 `/volume1/appdata/telegram-openlist-sync`，部署与迁移步骤见该目录下的 `README.md`。

qBittorrent 不属于此 Flake。NAS 上的程序、systemd 服务、Web UI 配置和密码均作为本机状态单独维护，不会被 NixOS 重建，也不会复制到其他主机。

磁盘 UUID 仍位于 `hosts/nas-linux`。它们用于准确挂载本机磁盘，不是认证凭据，也不能用来远程访问机器；换机器时必须重新生成或修改。

发布前可执行：

```bash
rg -n '(hashedPassword|Password_PBKDF2|ssh-(rsa|ed25519)|BEGIN .*PRIVATE KEY|api[_-]?key|token)' .
```

正常结果只应包含本说明中的检查命令和注释，不应包含真实值。
