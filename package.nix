
{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  rustPlatform,
  nodejs_22,
  pnpm,
  rustc,
  cargo,
  pkg-config,
  cmake,
  gcc,
  autoPatchelfHook,
  wrapGAppsHook4,
  pnpmConfigHook,
  glib,
  glib-networking,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  openssl,
  xz,
}:

let
  version = "3.22.0";

  src = fetchFromGitHub {
    owner = "tw93";
    repo = "Pake";
    rev = "V${version}";
    hash = "sha256-3CgEqCnG3ECIiwQBOi4wxd9GW2hjyBYZkHo+j7JI9FM=";
  };

  runtimeLibraries = [
    glib
    glib-networking
    gtk3
    webkitgtk_4_1
    libsoup_3
    openssl
    (lib.getOutput "out" xz)
  ];

in

stdenv.mkDerivation {
  pname = "griply";
  version = "1.0.0";

  inherit src;

  pnpmDeps = fetchPnpmDeps {
    pname = "pake-cli";
    inherit version src pnpm;

    fetcherVersion = 5;
    hash = "sha256-YOQ76IlWo24VKUyEGKmK0HFBngUNALqj221qOMeYXwo=";

    installFlags = [
      #"--no-frozen-lockfile"
      "--pm-on-fail=ignore"
    ];
};

  cargoDeps = rustPlatform.fetchCargoVendor {
    name = "griply-cargo-deps";
    src = "${src}/src-tauri";
    hash = "sha256-YOQ76IlWo24VKUyEGKmK0HFBngUNALqj221qOMeYXwo=";
  };

  nativeBuildInputs = [
    nodejs_22
    pnpm
    rustc
    cargo
    pkg-config
    cmake
    gcc
    pnpmConfigHook
    rustPlatform.cargoSetupHook
    autoPatchelfHook
    wrapGAppsHook4
  ];

  buildInputs = runtimeLibraries;

  cargoRoot = "src-tauri";

  LD_LIBRARY_PATH = lib.makeLibraryPath runtimeLibraries;

  buildPhase = ''
    runHook preBuild

    export CARGO_TARGET_DIR="$TMPDIR/cargo-target"
    export NO_UPDATE_NOTIFIER=1

    pnpm exec pake \
      https://app.griply.app \
      --name Griply \
      --no-bundle \
      --icon ${./assets/icon.png}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    mkdir -p $out/share/applications
    mkdir -p $out/share/icons/hicolor/256x256/apps

    install -Dm755 Griply-binary $out/bin/griply

    install -Dm644 ${./assets/icon.png} \
      $out/share/icons/hicolor/256x256/apps/griply.png

    cat > $out/share/applications/griply.desktop <<EOF
    [Desktop Entry]
    Name=Griply
    Comment=Griply task manager
    Exec=griply
    Terminal=false
    Type=Application
    Categories=Office;Utility;
    Icon=griply
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Griply desktop application packaged with Pake";
    homepage = "https://app.griply.app";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "griply";
  };
}

