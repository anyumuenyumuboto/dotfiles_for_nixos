# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL

{
  config,
  lib,
  pkgs,
  ...
}:

{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  environment.systemPackages = with pkgs; [ vim ];

  wsl.enable = true;
  wsl.defaultUser = "nixos";
  programs.zsh.enable = true;
  users.users.nixos.shell = pkgs.zsh;

  # enable docker
  virtualisation.docker.enable = true;
  users.users.nixos.extraGroups = [ "docker" ];

  # # SSHサーバーの有効化
  # services.openssh = {
  #   enable = true;
  #   settings = {
  #     PasswordAuthentication = true; # パスワード認証を許可（推奨: 後述の公開鍵認証へ切り替える）
  #     # PermitRootLogin = "no"; # セキュリティのためrootログインは禁止を推奨
  #   };
  # };

  # 1. SSHサーバーの設定とパスワード認証の無効化
  services.openssh = {
    enable = true;
    # sshd に実行時にこのファイルを読ませる（ビルド時には読まない）
    authorizedKeysFiles = [ config.sops.secrets."ssh-keys".path ];
    settings = {
      PasswordAuthentication = false; # パスワード認証の無効化
      KbdInteractiveAuthentication = false; # キーボードインタラクティブ認証の無効化
      PubkeyAuthentication = true; # 公開鍵認証の有効化

      #     # PermitRootLogin = "no"; # セキュリティのためrootログインは禁止を推奨
    };
  };

  # 2. ユーザーnixosの公開鍵を登録
  users.users.nixos = {
    isNormalUser = true;
    # 既存の設定（home, extraGroupsなど）はそのまま維持し、openssh属性を追加します
    # openssh.authorizedKeys.keys = [
    #   "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... termux" # ここにTermuxでコピーした公開鍵を貼り付け
    # ];
  };

  # ファイアウォールでSSHポート（22）を開放
  networking.firewall.allowedTCPPorts = [ 22 ];

  services.tailscale.enable = true;

  sops = {
    # 暗号化されたシークレットファイルのパス
    defaultSopsFile = ./secrets.yaml;
    defaultSopsFormat = "yaml";

    # 復号に使用する age の秘密鍵のパス
    age.keyFile = "/home/nixos/.config/sops/age/keys.txt";
    # SSH ホストキーを age 鍵として直接使う場合（オプション）
    # age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    secrets."ssh-keys" = {
      owner = "nixos";   # StrictModes と読み取り権限のためユーザー所有に
      mode = "0400";
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

  # [nix-community/nix-ld: Run unpatched dynamic binaries on NixOS [maintainer=@Mic92]](https://github.com/nix-community/nix-ld)
  programs.nix-ld.enable = true;
}
