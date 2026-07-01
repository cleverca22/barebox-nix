{
  inputs = {
    barebox = {
      url = "github:cleverca22/barebox/rpi-open-firmware-support";
      flake = false;
    };
    utils.url = "github:numtide/flake-utils";
  };
  outputs = { barebox, self, nixpkgs, utils }:
  utils.lib.eachDefaultSystem (system:
  let
    pkgs = import nixpkgs { inherit system; };
    mkImage = arch: prefix: inputs: defconfig: images:
      pkgs.stdenv.mkDerivation {
        src = barebox;
        name = "barebox-${defconfig}";
        ARCH = arch;
        CROSS_COMPILE = prefix;
        buildInputs = with pkgs; [ flex bison ] ++ (inputs pkgs);
        patchPhase = ''
          patchShebangs scripts/{genenv,gen-dtb-s}
        '';
        buildPhase = ''
          make ${defconfig}
          make -j 8
          ls -ltrh images/
        '';
        installPhase = ''
          mkdir $out
          cp -v images/${images} $out/
        '';
      };
    mkArm64Image = mkImage "arm64" "aarch64-none-elf-" (ps: with ps; [ pkgsCross.aarch64-embedded.stdenv.cc ]);
  in {
    packages = {
      rpi = mkArm64Image "rpi_defconfig" "barebox-raspberry-pi.img";
    };
  });
}
