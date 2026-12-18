
{
  lib,
  stdenv,
  autoPatchelfHook,
  wrapGAppsHook4,
  cacert,
  glib,
  glib-networking,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  openssl,
  xz,
  gsettings-desktop-schemas
}:

let
  runtimeLibraries = [
    glib
    glib-networking
    gsettings-desktop-schemas 
    gtk3
    webkitgtk_4_1
    libsoup_3
    openssl
    xz
  ];

in

stdenv.mkDerivation {
  pname = "griply";
  version = "1.0.0";

  src = ./binaries;

  dontUnpack = true;
  dontBuild = true;

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook4
  ];

  buildInputs = runtimeLibraries;

  # GIO TLS support
  GIO_EXTRA_MODULES = "${glib-networking}/lib/gio/modules";

  # System certificate bundle
  SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    mkdir -p "$out/share/applications"
    mkdir -p "$out/share/icons/hicolor/scalable/apps"

    install -Dm755 "$src/griply" "$out/bin/griply"

    install -Dm644 ${./assets/icon.svg} \
      "$out/share/icons/hicolor/scalable/apps/griply.svg"

    cat > "$out/share/applications/griply.desktop" <<EOF
    [Desktop Entry]
    Name=Griply
    Comment=A planner that puts your goals first
    Exec=griply
    Terminal=false
    Type=Application
    Categories=Office;Utility;
    Icon=griply
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Griply desktop application";
    homepage = "https://app.griply.app";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "griply";
  };
}

