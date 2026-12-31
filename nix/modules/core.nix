# ----------------------------------------------------------------------------
# CLI baseline every host gets.
# ----------------------------------------------------------------------------
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  dotfiles = ../../config;
  username = config.core.username;

  pkgs-unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfreePredicate = pkg: lib.getName pkg == "claude-code";
  };

  # Executables from config/bin[/<subdir>] as ~/.local/bin entries
  binScripts =
    subdir:
    let
      root = dotfiles + "/bin${subdir}";
    in
    lib.optionalAttrs (builtins.pathExists root) (
      lib.mapAttrs' (
        name: _:
        lib.nameValuePair ".local/bin/${name}" {
          source = root + "/${name}";
          executable = true;
        }
      ) (lib.filterAttrs (_: type: type == "regular") (builtins.readDir root))
    );

  # Just these commands from a package that ships more (a client next to
  # its server), so the rest stays off PATH.
  commandsFrom =
    pkg: names:
    pkgs.runCommand "${lib.getName pkg}-${lib.concatStringsSep "-" names}" { } ''
      mkdir -p $out/bin
      ${lib.concatMapStrings (n: "ln -s ${pkg}/bin/${n} $out/bin/${n}\n") names}
    '';

  # yazi plugins. The list comes from config/yazi/package.toml
  yaziPluginFiles =
    let
      deps =
        (builtins.fromTOML (builtins.readFile (dotfiles + "/config/yazi/package.toml"))).plugin.deps
          or [ ];
      names = map (d: lib.last (lib.splitString ":" (lib.last (lib.splitString "/" d.use)))) deps;
      missing = builtins.filter (n: !(pkgs.yaziPlugins ? ${n})) names;
    in
    lib.throwIf (missing != [ ])
      "yazi plugins in package.toml but absent from nixpkgs yaziPlugins: ${lib.concatStringsSep ", " missing}"
      (builtins.listToAttrs (
        map (n: {
          name = "yazi/plugins/${n}.yazi";
          value.source = pkgs.yaziPlugins.${n};
        }) names
      ));
in
{
  # per-host knobs
  # ---------------------------------------------
  options.core = {
    username = lib.mkOption {
      type = lib.types.str;
      description = "The primary user (uid 1000), owner of the deployed dotfiles.";
    };

    sshAutostart = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Start sshd at boot. Off by default.";
    };
  };

  config = {
    # nix
    # ---------------------------------------------
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];


    # console
    # ---------------------------------------------
    console = {
      font = "ter-d24b";
      keyMap = pkgs.runCommand "us-capslock-escape.map" { } ''
        gunzip -c ${pkgs.kbd}/share/keymaps/i386/qwerty/us.map.gz > $out
        echo 'keycode 58 = Escape' >> $out
      '';
      packages = [ pkgs.terminus_font ];
    };

    # the pc speaker beeps on every boot and on every console bell
    boot.blacklistedKernelModules = [ "pcspkr" ];


    # users
    # ---------------------------------------------
    users.users.${username} = {
      isNormalUser = true;
      uid = 1000;
      extraGroups = [
        "wheel"
        "video"
        "input"
      ];
      shell = pkgs.zsh;
    };


    # packages
    # ---------------------------------------------
    environment.systemPackages = with pkgs; [
      # shell, terminal & files
      bat
      dua
      eza
      fd
      fzf
      jq
      yq-go
      kitty.terminfo
      ouch
      unrar
      # Same upstream as arch's 7zip, but nixpkgs names the command
      # 7zz, so add a 7z link to match arch.
      _7zz
      (runCommand "7z" { } ''
        mkdir -p $out/bin
        ln -s ${_7zz}/bin/7zz $out/bin/7z
      '')
      ripgrep
      starship
      tmux
      pkgs-unstable.herdr # not in 26.05
      yazi
      zoxide

      # system monitors & info
      bottom
      btop
      fastfetch

      # git & code
      git
      delta
      gh
      lazygit
      tokei

      # editor
      neovim
      glow
      tealdeer

      # mail & feeds
      aerc
      newsboat

      # secrets
      age
      pass

      # basics other distros ship and nixos does not
      bc
      curl
      diffutils
      file
      gawk
      man-pages
      openssl
      rsync
      sshfs
      unzip

      # nvim toolchain
      jdk17
      nodejs
      python3
      tree-sitter
      gcc
      gnumake
      shellcheck
      shfmt
      nil # language server for nix
      nixfmt
      (callPackage ../packages/jenkins-lint.nix { })

      # rust
      # For small projects. Others bring their own toolchain in a dev shell.
      cargo
      (callPackage ../packages/rustc-with-src.nix { })
      clippy
      rustfmt

      # python tooling
      uv

      # cloud & devops
      ansible
      ansible-lint
      argocd
      awscli2
      cloudflared
      kubernetes-helm
      kubectl
      linode-cli
      (commandsFrom grafana-loki [ "logcli" ])
      opentofu
      s5cmd
      sops
      steampipe

      # databases
      (commandsFrom postgresql [ "psql" ])
      mariadb.client # mysql: talks to mysql 8 servers too
      (commandsFrom redis [ "redis-cli" ])

      # networking
      dig
      mtr
      sshpass
      swaks
      tcpdump
      (commandsFrom inetutils [ "telnet" ])
      traceroute
      whois

      # ai
      pkgs-unstable.claude-code
      pkgs-unstable.codex
      ollama
      opencode

      # proxy
      sing-box
      tor

      # misc
      ventoy
      xdg-ninja
      android-tools
      android-file-transfer # aft-mtp-mount
    ];

    # libmtp's udev rules mark mtp phones as media players, which systemd
    # opens to the logged-in user
    services.udev.packages = [ pkgs.libmtp.out ];

    # additive across modules: each declares the unfree names it pulls in
    nixpkgs.config.allowUnfreePackages = [
      "claude-code"
      "unrar"
      "ventoy"
    ];

    # ventoy bundles prebuilt blobs nixpkgs will not vouch for (nixpkgs#404663).
    nixpkgs.config.allowInsecurePredicate = pkg: lib.getName pkg == "ventoy";

    programs.nix-ld.enable = true;


    # gnupg
    # ---------------------------------------------
    # nixpkgs' gnupg ships no pinentry.
    programs.gnupg.agent.enable = true;


    # ssh
    # ---------------------------------------------
    # One ssh-agent per login (user service).
    programs.ssh.startAgent = true;

    # Provisioned, not running: sshd_config and the host keys exist so a
    # `systemctl start sshd` is all it takes to reach a desktop from another
    # machine. Hosts that want it at boot set core.sshAutostart.
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = true; # the primary user logs in by password
        PermitRootLogin = "no";
        # nixos's defaults plus the non-etm sha2 macs.
        Macs = [
          "hmac-sha2-512-etm@openssh.com"
          "hmac-sha2-256-etm@openssh.com"
          "umac-128-etm@openssh.com"
          "hmac-sha2-512"
          "hmac-sha2-256"
        ];
      };
    };

    # the openssh module wires sshd into multi-user.target; drop that unless
    # the host opts in
    systemd.services.sshd.wantedBy = lib.mkForce (
      lib.optional config.core.sshAutostart "multi-user.target"
    );


    # zsh
    # ---------------------------------------------
    programs.zsh = {
      enable = true;
      shellInit = builtins.readFile (dotfiles + "/etc/zsh/zshenv");
      promptInit = "";
      enableCompletion = false;
    };
    environment.binsh = "${pkgs.dash}/bin/dash";

    # dirs the shell config writes into
    systemd.user.tmpfiles.users.${username}.rules = [
      "d %h/.cache/less"
      "d %h/.cache/zsh"
      "d %h/.local/share/redis"
      "d %h/.local/share/zsh"
    ];


    # claude code
    # ---------------------------------------------
    # Settings come from three places. Claude merges every *.json in
    # managed-settings.d in name order, on top of ~/.claude/settings.json:
    #   10-dotfiles.json          shared, from this repo
    #   50-private.json           this machine only, never in the repo
    #   ~/.claude/settings.json   written by claude itself (/model, /effort)
    # The two here win over the last one, so /config can't change their keys.
    environment.etc."claude-code/managed-settings.d/10-dotfiles.json" = {
      source = dotfiles + "/etc/claude-code/10-dotfiles.json";
      mode = "0644";
    };

    # A plain link, like the private zsh files. Claude skips it while the file
    # is missing, but refuses to start if it isn't valid json.
    environment.etc."claude-code/managed-settings.d/50-private.json".source =
      "${config.users.users.${username}.home}/assets/config/claude/settings.json";


    # home-manager
    # ---------------------------------------------
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.backupFileExtension = "hm-backup";
    # a function, so lib here is home-manager's (lib.hm.dag)
    home-manager.users.${username} =
      { lib, ... }:
      {
      home.stateVersion = config.system.stateVersion;

      xdg.configFile =
        let
          coreDirs = [
            "aerc"
            "bat"
            "bottom"
            "environment.d"
            "fastfetch"
            "git"
            "glow"
            "herdr"
            "lazygit"
            "newsboat"
            "nvim"
            "opencode"
            "shell"
            "tmux"
            "yazi"
          ];
        in
        lib.genAttrs coreDirs (dir: {
          source = dotfiles + "/config/${dir}";
          recursive = true;
        })
        # yazi's plugins/ is untracked (ya pkg owns it on arch), so the flake
        # never copies it -- deploy them from nixpkgs instead
        // yaziPluginFiles;

      home.file =
        binScripts ""
        // binScripts "/linux"
        // {
          ".ssh/config".source = dotfiles + "/ssh/config";
        };

      # Files claude code reads from ~/.claude and nowhere else, copied into
      # that folder. ~/.claude itself is left alone: with the data drive it
      # stays the link to the drive.
      home.activation.claudeFiles = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        run mkdir -p "$HOME/.claude"
        run cp -r --remove-destination --no-preserve=mode ${dotfiles + "/claude"}/. "$HOME/.claude/"
      '';

      # herdr runs a plugin only once it is registered, and remembers the real
      # path, so the link in ~/.config would go stale. Register the store path
      # on every switch instead. A failure must not stop the switch.
      home.activation.herdrAgentIcon = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        run --silence ${pkgs-unstable.herdr}/bin/herdr plugin link ${dotfiles + "/config/herdr/agent-icon"} \
          || warnEcho "herdr: could not register the agent icon plugin"
      '';
    };
  };
}
