{
  lib,
  rustPlatform,
  pkg-config,
  makeWrapper,
  libpulseaudio,
  udev,
  libglvnd,
  wayland,
  libxkbcommon,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
}:
let
  uiLibraries = [
    libglvnd
    wayland
    libxkbcommon
    libx11
    libxcursor
    libxi
    libxrandr
  ];
in
rustPlatform.buildRustPackage {
  pname = "mickey";
  version = (lib.importTOML ../crates/mickey/Cargo.toml).package.version;
  src = lib.cleanSource ../.;
  cargoLock.lockFile = ../Cargo.lock;
  passthru = { inherit uiLibraries; };

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];
  buildInputs = [
    libpulseaudio
    udev
    wayland
  ];

  cargoBuildFlags = [ "--workspace" ];
  cargoTestFlags = [ "--workspace" ];

  postInstall = ''
    install -Dm644 packaging/linux/mickey-settings.desktop "$out/share/applications/mickey-settings.desktop"
    install -Dm644 packaging/linux/mickey.png "$out/share/icons/hicolor/256x256/apps/mickey.png"
    install -Dm644 packaging/linux/99-mickey-uinput.rules "$out/lib/udev/rules.d/99-mickey-uinput.rules"
    install -Dm644 LICENSE "$out/share/licenses/mickey/LICENSE"
    wrapProgram "$out/bin/mickey-ui" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath uiLibraries}:/run/opengl-driver/lib"
  '';

  meta = {
    description = "Share a keyboard and mouse across computers";
    homepage = "https://github.com/EduardoMG12/mickey";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.pschmitt ];
    mainProgram = "mickey";
    platforms = [ "x86_64-linux" ];
  };
}
