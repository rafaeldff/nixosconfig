{ config, pkgs, lib, ... }:

let
  # Building jdk25 from source with enableJavaFX fails
  # (https://github.com/NixOS/nixpkgs/issues/412283, still open). Zulu ships
  # a prebuilt JDK+JavaFX binary, so it sidesteps that build and its native
  # libs are autoPatchelf'd against nixpkgs, so no LD_LIBRARY_PATH needed.
  # Tools relying on javafx (e.g. morse) must exclude their own
  # org.openjfx/javafx-* deps and add `--add-modules javafx.controls,...`
  # so they use this JDK's bundled modules instead of unpatched Maven jars.
  jdk25WithJFX = pkgs.zulu25.override { enableJavaFX = true; };
in
{
  home.packages =
    with pkgs; [

    # dev
    #python2
    # gitFull conflicts with git #XXX
    openjdk25
    maven
    visualvm
    jetbrains.idea
    awscli2
    github-cli

    (clojure.override {
      jdk = jdk25WithJFX;
    })


    leiningen

    #clj-kondo

    perf

    # virtualization
    vagrant

    # infosec
    nssTools

    vscode
    glibc
    gnumake

    # web ui
    ncurses.dev
    confluent-platform
    ];

    #virtualisation.virtualbox.host.enable = true; #XXX

    programs.difftastic = {
      enable = true;
      git.enable = true;
    };

    programs.git = {
      enable = true;
      lfs = {
	enable = true;
	skipSmudge = true;
      };
      settings = {
        user.name = "Rafael de F. Ferreira";
        user.email = "rafael.ferreira@nubank.com.br";
        alias = {
          l = "log --pretty=format:\"%h %ad | %s%C(yellow)%d%Creset [%an %ar]\" --graph --date=short";
          report = "!git fetch origin && git --no-pager log  --pretty=format:\"%<(22)%an %<(11)%ar | %s%C(yellow)%d%Creset\"  --date=short  --since \"2 weeks ago\" --all --color=always | grep -v 'lint fix'";
          syncmain = "!git checkout main && git pull --ff-only origin main && git checkout - && git merge main";
          p = "pull --ff-only  --prune";
          recent = "branch --sort=-committerdate --format=\"%(committerdate:relative)%09%(align:width=32)%(refname:short)%(end) %(authorname)\"";
          bl = "blame -w -C -C -C";
          forcepush = "push --force-with-lease";
        };
        push = { default = "upstream"; };
        "url \"git@github.com:\"" = { insteadOf = "https://github.com/"; };
        "color" = { ui = true; };
        "merge" = { conflictstyle = "diff3" ; };
        "diff \"class\"" = {
          textconv = "javap";
          binary = true;
        };
        "diff \"clojure\"" = {
          xfuncname = "(^\\(.*|\\s*\\(defn.*)";
        };
        "init" = {
          defaultBranch = "main";
        };
        rerere.enabled = true;
        branch.sort = "-committerdate";
      };
      ignores = import ./git-ignore.nix;
      attributes = import ./git-attributes.nix;
      includes = [
        {
          path = "~/.nugitconfig";
          condition = "gitdir:~/dev/nu/";
        }
      ];
    };

  }
