# claude-launch, the home screen `claude` opens (github.com/adishourya/claude-launch, flake input
# claude-launch): account tabs, plan usage, conversations. dotfiles/zsh/claude.zsh wraps it,
# doing the `cd` and starting claude with the chosen account's config dir.
{ pkgs, inputs, ... }:

{
  home.packages = [ (pkgs.callPackage "${inputs.claude-launch}/package.nix" { }) ];
}
