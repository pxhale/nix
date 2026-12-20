{ config, ... }:

{

  programs.zsh = {
    enable = true;
    enableCompletion = false;
    zplug.enable = true;
    zplug.plugins = [
    { name = "marlonrichert/zsh-autocomplete"; }
    ];
    oh-my-zsh.enable = true;
    oh-my-zsh.theme = "robbyrussell";
    oh-my-zsh.plugins = [ "git" "zsh-autosuggestions" "zsh-syntax-highlighting" ];
    history = {
      path = "${config.home.homeDirectory}/.zsh_history";
      size = 1000000000;
      save = 1000000000;
      extended = true;
    };
    shellAliases = {
      ll = "ls -al --color=auto";
      nv = "nvim";
      v = "nvim";
      vi = "nvim";
      vim = "nvim";
      c = "code";
      lzg = "lazygit";
      multipull = "fd . --min-depth 1 --max-depth 3 --type d -x git -C {} pull";
      restartpipewire = "systemctl --user stop pipewire pipewire-pulse wireplumber && rm -rf ~/.local/state/wireplumber/ ~/.local/state/pipewire/ && systemctl --user start pipewire pipewire-pulse wireplumber";
      rmcache = "rm -rf ~/.cache/*";
      rmdavincicache = ''rm -rf ~/CacheClip ~/ProxyMedia ~/.gallery ~/"Resolve Project Backups" ~/"DaVinci Resolve Media"'';
      playf = ''file=$(fd -t f -e mp4 -e mkv -e wav -e mp3 -e flac -e mov -e webm -0 | fzf --read0); [ -n "$file" ] && { nohup mpv "$file" >/dev/null 2>&1 & disown; exit; }'';
      nvfind = "fd --type f --hidden --exclude .git | fzf --height 40% --layout=reverse --print0 | xargs -0 nvim";
      vfind = "fd --type f --hidden --exclude .git | fzf --height 40% --layout=reverse --print0 | xargs -0 nvim";
      vimgrep = ''(ulimit -v 2097152; fzf --disabled --ansi --bind "start:reload:rg --hidden --column --line-number --no-heading --color=always --smart-case --max-filesize 200M -- '''" --bind "change:reload:rg --hidden --column --line-number --no-heading --color=always --smart-case --max-filesize 200M -- {q} || true" --delimiter : --nth 1.. --bind 'enter:become(nvim {1} +{2})')'';
          vgrep = "vimgrep";
          nvgrep = "vimgrep";
          nvimgrep = "vimgrep";
          oo = "cd ~/Documents/obsidian-vault/ && nvim . -c NvimTreeToggle";
          od = ''cd ~/Documents/obsidian-vault/ && nvim +"lua local p=\"Daily Notes/\"..os.date(\"%Y-%m-%d\")..\".md\"; if vim.fn.filereadable(p)==1 then vim.cmd(\"edit \"..p) else vim.ui.input({prompt=\"Create today’s note? (y/n): \"}, function(i) if i and i:lower()==\"y\" then vim.cmd(\"edit \"..p) end end) end"'';
          mkvenv = "python3 -m venv .venv && . .venv/bin/activate";
    };
    initContent = ''
      auto_venv() { current_venv=""; [ -n "$VIRTUAL_ENV" ] && current_venv="$(dirname "$VIRTUAL_ENV")"; project_root="$PWD"; while [ "$project_root" != "/" ] && [ ! -d "$project_root/.venv" ]; do project_root="$(dirname "$project_root")"; done; if [ ! -d "$project_root/.venv" ]; then if [ -n "$VIRTUAL_ENV" ]; then if command -v deactivate >/dev/null 2>&1; then deactivate; else venv_bin="''${VIRTUAL_ENV}/bin"; case ":$PATH:" in *":$venv_bin:"*) PATH="''${PATH//:$venv_bin:/:}" ;; "$venv_bin:"*) PATH="''${PATH#$venv_bin:}" ;; esac; unset VIRTUAL_ENV _OLD_VIRTUAL_PS1; fi; fi; return 0; fi; if [ "$project_root/.venv" != "$current_venv" ]; then if [ -n "$VIRTUAL_ENV" ]; then if command -v deactivate >/dev/null 2>&1; then deactivate; else venv_bin="''${VIRTUAL_ENV}/bin"; case ":$PATH:" in *":$venv_bin:"*) PATH="''${PATH//:$venv_bin:/:}" ;; "$venv_bin:"*) PATH="''${PATH#$venv_bin:}" ;; esac; unset VIRTUAL_ENV _OLD_VIRTUAL_PS1; fi; fi; . "$project_root/.venv/bin/activate"; fi; }; autoload -U add-zsh-hook; add-zsh-hook chpwd auto_venv; auto_venv
    '';
  };

programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [ "--cmd cd" ];
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

}
