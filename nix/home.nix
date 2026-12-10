{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.stickman-video-director;
in {
  options.programs.stickman-video-director = {
    enable = lib.mkEnableOption "the scoped offline Stickman CLI; no login, rendering, or agent startup";
    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default =
        if cfg.enable
        then pkgs.stickman-video-director or null
        else null;
      description = "Offline runtime (normally from the Stickman producer's overlay).";
    };
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.package != null;
        message = "Stickman runtime needs the x86_64-linux overlay or an explicit compatible package.";
      }
    ];
    home.packages = lib.optional (cfg.package != null) cfg.package;
  };
}
