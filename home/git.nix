# git, signing in to GitHub through gh
{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user.name = "Adi";
      user.email = "shourya.aditya10@gmail.com";
      credential."https://github.com".helper = [ "" "!${pkgs.gh}/bin/gh auth git-credential" ];
      credential."https://gist.github.com".helper = [ "" "!${pkgs.gh}/bin/gh auth git-credential" ];
    };
  };
}
