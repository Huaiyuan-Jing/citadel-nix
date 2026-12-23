{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  webkitgtk_4_1,
  gtk3,
  libsoup_3,
  glib-networking,
  openssl,
  sqlite,
  dbus,
  poppler-utils,
}: let
  # Written by update.sh.
  source = lib.importJSON ./source.json;
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "citadel";
    inherit (source) version;

    # Upstream's release build: building from source needs Bun and a pinned
    # Rust toolchain.
    src = fetchurl {
      url = "https://github.com/everydaythingssoftware/citadel/releases/download/v${finalAttrs.version}/Citadel_${finalAttrs.version}_amd64.deb";
      inherit (source) hash;
    };

    nativeBuildInputs = [dpkg autoPatchelfHook wrapGAppsHook3];
    buildInputs = [
      webkitgtk_4_1
      gtk3
      libsoup_3
      glib-networking
      openssl
      sqlite
      dbus
      stdenv.cc.cc.lib
    ];

    dontConfigure = true;
    dontBuild = true;

    unpackPhase = ''
      runHook preUnpack
      dpkg-deb -x $src .
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r usr/. $out
      runHook postInstall
    '';

    # pdftoppm draws covers for added PDFs.
    preFixup = ''
      gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [poppler-utils]})
    '';

    meta = {
      description = "Ebook library manager for Calibre libraries";
      homepage = "https://citadel.page";
      changelog = "https://github.com/everydaythingssoftware/citadel/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.mit;
      platforms = ["x86_64-linux"];
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "Citadel";
    };
  })
