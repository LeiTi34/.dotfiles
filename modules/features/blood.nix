{ config, lib, ... }:
let
  version = "0.0.30";
  hash = "sha256-Y0cJpd89zqC2kirW1IxCbP6SmH8UV8ShPmeKtJFc8as=";
in
{
  # Blood compiler, including the language server (`blood lsp`) nvim uses. Not
  # in nixpkgs; this wraps the release tarball.
  flake.homeModules.blood =
    { pkgs, ... }:
    let
      blood = pkgs.stdenv.mkDerivation {
        pname = "blood";
        inherit version;
        src = pkgs.fetchurl {
          url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-linux-x86_64.tar.gz";
          inherit hash;
        };
        sourceRoot = ".";
        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];
        # std-store is content-addressed, so only the two executables are patched.
        dontAutoPatchelf = true;
        dontStrip = true;
        dontPatchELF = true;
        dontPatchShebangs = true;
        # `blood` finds std-store and share next to its resolved path. It links
        # with clang, which is only on its own PATH because clang and gcc both
        # provide `cc`.
        installPhase = ''
          runHook preInstall
          mkdir -p $out/share/blood $out/bin
          cp -a blood blood-dev std-store share LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt $out/share/blood/
          for b in blood blood-dev; do
            makeWrapper $out/share/blood/$b $out/bin/$b \
              --prefix PATH : ${lib.makeBinPath [ pkgs.clang ]}
          done
          runHook postInstall
        '';
        postFixup = ''
          autoPatchelf --no-recurse $out/share/blood
        '';
        meta = {
          description = "Compiler and tools for the Blood programming language";
          homepage = "https://blood-lang.org";
          license = lib.licenses.mit;
          platforms = [ "x86_64-linux" ];
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          mainProgram = "blood";
        };
      };
    in
    {
      home.packages = [ blood ];
    };

  flake.modules.nixos.blood = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.blood
    ];
  };
}
