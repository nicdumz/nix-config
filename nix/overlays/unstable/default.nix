{
  channels,
  ...
}:

_final: _prev: {
  # Always pick up the latest VSCodium. Helps with extension compatibility.
  inherit (channels.nixpkgs-unstable) vscodium;
  # Things are still moving a lot and unstable is a lot more useable.
  inherit (channels.nixpkgs-unstable) jujutsu;
  inherit (channels.nixpkgs-unstable) pulumi; # stable is "very old"
  inherit (channels.nixpkgs-unstable) claude-code; # AI AI
}
