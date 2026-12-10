{
  description = "Private local Stickman Video Director skill bundle and scoped offline runtime";

  # Match the consumer initially; consumers should also follow their own pin.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/619c39f6eac5d1ed6b8f073a9414baf7034b2356";

  outputs = {
    self,
    nixpkgs,
  }: let
    inherit (nixpkgs) lib;
    each = lib.genAttrs ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];
    forSystem = system:
      import nixpkgs {
        inherit system;
        overlays = [self.overlays.default];
      };
  in {
    overlays.default = final: prev:
      {
        stickman-video-director-bundle = final.callPackage ./nix/bundle.nix {};
        stickman-video-director-skills = final.callPackage ./nix/skills.nix {};
      }
      // lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
        stickman-video-director = final.callPackage ./nix/runtime.nix {};
      };

    packages = each (system: let
      pkgs = forSystem system;
    in
      {
        bundle = pkgs.stickman-video-director-bundle;
        skills = pkgs.stickman-video-director-skills;
      }
      // lib.optionalAttrs (system == "x86_64-linux") {
        default = pkgs.stickman-video-director;
        runtime = pkgs.stickman-video-director;
      });

    homeManagerModules.default = import ./nix/home.nix;

    checks = each (system: let
      pkgs = forSystem system;
    in
      {
        inherit (self.packages.${system}) skills;
      }
      // lib.optionalAttrs (system == "x86_64-linux") (import ./tests {inherit pkgs;}));
  };
}
