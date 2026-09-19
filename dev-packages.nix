{ config, pkgs, ... }:


{
  environment.systemPackages =
    let
    in
    with pkgs; [
    
    # dev
    #python2
    gitFull
    openjdk11
    maven
    visualvm
    jetbrains.idea
    #(idea.idea-ultimate.overrideAttrs (old: rec {
      #version = "2018.1.4";
      #src = fetchurl {
        #url = "https://download.jetbrains.com/idea/ideaIC-${version}.tar.gz";
        #sha256 = "1qb425wg4690474g348yizhkcqcgigz2synp4blcfv4p0pg79ri6"; 
      #};
    #}))
    # mat
    awscli
    github-cli

    # clojure itself comes from home/dev-packages.nix (home-manager), which
    # uses a JDK with JavaFX support for morse; keeping it here too would
    # install a second, conflicting clojure binary.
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


    # node stuff (e.g. for gemini cli)
    nodejs_22
    #nodePackages.npm
    #nodePackages.npx

    ];

    #nixpkgs.config.packageOverrides = pkgs: rec {
      #leiningen = pkgs.leiningen.override {
        #jdk = pkgs.openjdk10;
      #};
    #};

    # Disabled: VirtualBox modules don't build with kernel 6.19
    # virtualisation.virtualbox.host.enable = true;
}
