# Python via uv (its own Python builds), PyPI wheels like torch+CUDA, and prebuilt
# binaries in ~/.local/bin: all run through nix-ld with these libraries.
{ config, pkgs, ... }:

{
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      zstd
      openssl
      glib
      libGL
      libglvnd
      libxkbcommon
      fontconfig
      freetype
      dbus
      expat
      alsa-lib
      wayland
      libx11
      libxext
      libxrender
      libxi
      libxcursor
      libxrandr
      # ~/.local/bin/runeterm (wgpu: loads Vulkan/EGL at runtime)
      vulkan-loader
      # ~/.local/bin/ghostty (custom build)
      gtk4
      libadwaita
      gtk4-layer-shell
      # NVIDIA userspace (libcuda.so) so torch's CUDA wheels find the driver
      config.hardware.nvidia.package
    ];
  };

  # CUDA packages from nixpkgs come prebuilt from here instead of compiling for hours
  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };
}
