{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
  # Where the game is kept, e.g. "$HOME/Games/EightBitRPGCreator".
  # null: ~/.local/share/eight-bit-rpg-creator
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "EIGHTBITRPGCREATOR_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export EIGHTBITRPGCREATOR_DIR="''${EIGHTBITRPGCREATOR_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "eight-bit-rpg-creator";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./eight-bit-rpg-creator ./icon.png ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "eight-bit-rpg-creator";
      desktopName = "8-Bit RPG Creator";
      comment = "Make a role-playing game of your own";
      exec = "eight-bit-rpg-creator";
      icon = "eight-bit-rpg-creator";
      categories = [ "Game" ];
      startupWMClass = "stdrt.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 eight-bit-rpg-creator $out/bin/eight-bit-rpg-creator
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/eight-bit-rpg-creator.png
    install -Dm755 cover $out/libexec/eight-bit-rpg-creator/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/eight-bit-rpg-creator ${lib.escapeShellArgs wrapperArgs} --set EIGHTBITRPGCREATOR_COVER $out/libexec/eight-bit-rpg-creator/cover
  '';

  meta = {
    description = "Setup and launcher for 8-Bit RPG Creator (2014) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/eight-bit-rpg-creator";
    license = lib.licenses.mit;
    mainProgram = "eight-bit-rpg-creator";
    platforms = [ "x86_64-linux" ];
  };
}
