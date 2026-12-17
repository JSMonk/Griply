{ pkgs ? import <nixpkgs> {} }:

let
  libraries = with pkgs; [
    glib
    gtk3
    webkitgtk_4_1
    libsoup_3
    openssl
    xz
    libayatana-appindicator
    glib-networking
    gsettings-desktop-schemas 
  ];

  developmentLibraries = with pkgs; [
    glib.dev
    gtk3.dev
    webkitgtk_4_1.dev
    libsoup_3.dev
    openssl.dev
    xz.dev
    libayatana-appindicator.dev
  ];

in pkgs.mkShell {
  packages = with pkgs; [
    nodejs
    rustc
    cargo
    pkg-config
    cmake
    gcc
    cacert
  ];

  buildInputs = libraries;

  PKG_CONFIG_PATH =
    pkgs.lib.makeSearchPath "lib/pkgconfig" developmentLibraries;

  LD_LIBRARY_PATH =
    pkgs.lib.makeLibraryPath libraries;

  # Expose schema paths so WebKitGTK can render CSS correctly
  XDG_DATA_DIRS = pkgs.lib.concatStringsSep ":" [
    "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
    "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
    "${pkgs.shared-mime-info}/share"
  ];

  GIO_EXTRA_MODULES = "${pkgs.glib-networking}/lib/gio/modules";
  SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";

  # Force WebKitGTK to drop the glitchy hardware DMABUF path on Wayland
  WEBKIT_DISABLE_DMABUF_RENDERER = "1";
}
