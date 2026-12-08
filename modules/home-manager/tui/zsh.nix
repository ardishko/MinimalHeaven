{
  config,
  pkgs,
  hostname,
  ...
}:
{
  programs.zsh = {
    enable = true;
    autosuggestion = {
      enable = true;
      strategy = [ "completion" ];
    };
    enableCompletion = true;
    oh-my-zsh = {
      enable = true;
      theme = "duellj";
    };
    shellAliases = {
      ll = "ls -l";
      ".." = "cd ..";
      ssh-generate-keys = "echo run: ssh-keygen -t ed25519 -C 'example@your-email.com'";
      wirelessinfo = "for i in $(${pkgs.iw}/bin/iw dev | ${pkgs.gawk}/bin/awk '/Interface/{print $2}'); do ${pkgs.iw}/bin/iw dev \"$i\" link 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q 'Connected to' && ${pkgs.iw}/bin/iw dev \"$i\" link; done";
    };
    syntaxHighlighting.enable = true;
    initContent = ''
        _can_notify() {
          [[ -n "$DBUS_SESSION_BUS_ADDRESS" || -S "$XDG_RUNTIME_DIR/bus" ]] || return 1
          [[ "$(${pkgs.systemd}/bin/busctl --user --timeout=1 --no-legend list 2>/dev/null)" == *org.freedesktop.Notifications* ]]
        }

        _notify() { _can_notify && ${pkgs.libnotify}/bin/notify-send "$@" }

        autoload -Uz add-zsh-hook
        _cmd_start_time=0
        _timer_start() { _cmd_start_time=$SECONDS }
        _timer_end() {
          local elapsed=$(( SECONDS - _cmd_start_time ))
          if (( elapsed >= 10 && _cmd_start_time > 0 )); then
            _notify "Terminal" "Command finished (''${elapsed}s)"
          fi
          _cmd_start_time=0
        }
        add-zsh-hook preexec _timer_start
        add-zsh-hook precmd _timer_end

        setopt prompt_subst
        _TMUX_SEG=""
        _tmux_seg() {
          [[ -n $TMUX ]] || { _TMUX_SEG=""; return }
          local s
          s=$(tmux display-message -p '#S:#I' 2>/dev/null) || return
          s=''${s//\%/%%}
          _TMUX_SEG=$' - %{\e[0;34m%}%B[%b%{\e[0;${
            if hostname == "theseus" || hostname == "jd" then "31" else "32"
          }m%}'"$s"$'%{\e[0;34m%}%B]%b%{\e[0m%}'
        }
        add-zsh-hook precmd _tmux_seg

        sudo() {
          if ! command sudo -n true 2>/dev/null; then
            _notify "Terminal" "Password required"
          fi
          command sudo "$@"
        }

        _nixos_rebuild() {
          local mode=$1; shift
          local flake="${config.home.homeDirectory}/NixOS/OuterHeaven"
          git -C "$flake" add -A || return 1
          echo "Staged all changes in $flake"
          sudo nixos-rebuild "$mode" --flake "$flake" "$@"
        }
        rebuild() { _nixos_rebuild switch "$@" }
        rebuild-boot() { _nixos_rebuild boot "$@" }
        PROMPT=$'%{\e[0;34m%}%B┌─[%b%{\e[0m%}%{\e[1;32m%}%n%{\e[1;34m%}@%{\e[0m%}%{\e[0;36m%}%m%{\e[0;34m%}%B]%b%{\e[0m%} - %b%{\e[0;34m%}%B[%b%{\e[1;37m%}%~%{\e[0;34m%}%B]%b%{\e[0m%} - %{\e[0;34m%}%B[%b%{\e[0;33m%}%!%{\e[0;34m%}%B]%b%{\e[0m%} - %{\e[0;34m%}%B[%b%{\e[0;33m%}%*%{\e[0;34m%}%B]%b%{\e[0m%}
      %{\e[0;34m%}%B└─%B[%{\e[1;35m%}$%{\e[0;34m%}%B]%{\e[0m%}%b '
        RPROMPT=""
    '';
  };
}
