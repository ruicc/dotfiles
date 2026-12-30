# Opt-in. Homebrew itself must already be installed.
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Stop the switch instead of removing anything not listed here.
      cleanup = "check";
    };
    casks = [
      "iterm2"
      "macvim-app"
    ];
  };
}
