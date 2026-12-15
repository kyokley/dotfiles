{
  lib,
  hyprland,
  hyprlandPlugins,
  binutils,
  src,
}:
(hyprlandPlugins.override {inherit hyprland;}).mkHyprlandPlugin {
  pluginName = "HyprWindowShade";
  version = "0-unstable-${builtins.substring 0 7 src.rev}";
  inherit src;

  nativeBuildInputs = [binutils];
  dontConfigure = true;
  makeFlags = ["all"];

  installPhase = ''
    runHook preInstall
    install -Dm644 HyprWindowShade.so "$out/lib/HyprWindowShade.so"
    runHook postInstall
  '';

  meta = {
    description = "Per-window fragment shaders for Hyprland";
    homepage = "https://github.com/ManofJELLO/HyprWindowShade";
    platforms = lib.platforms.linux;
  };

  passthru = {inherit hyprland;};
}
