# pdfterm: PDF viewer for Kitty-protocol terminals (flake input pdfterm, not a flake itself).
# Upstream's build.rs downloads PDFium during the build, which the sandbox can't; fetch the
# same tarball here (same pinned revision and sha256 as build.rs) and have build.rs read it.
{ inputs, pkgs, ... }:

let
  pdfiumArchive = pkgs.fetchurl {
    url = "https://github.com/bblanchon/pdfium-binaries/releases/download/chromium%2F8125/pdfium-linux-x64.tgz";
    sha256 = "e1c3ce6e270cb5e0c20816b379ad9f2c1309972697c505f508de92bf5e7d6659";
  };

  pdfterm = pkgs.rustPlatform.buildRustPackage {
    pname = "pdfterm";
    version = "0.1.0-${builtins.substring 0 7 (inputs.pdfterm.rev or "dirty")}";
    src = inputs.pdfterm;
    cargoLock.lockFile = "${inputs.pdfterm}/Cargo.lock";

    postPatch = ''
      substituteInPlace build.rs \
        --replace-fail 'let mut response = agent.get(&url).call()?;' "" \
        --replace-fail 'let bytes = response.body_mut().read_to_vec()?;' \
                       'let _ = (&agent, &url); let bytes = std::fs::read("${pdfiumArchive}")?;'
    '';

    # the tests drive PDFium and the terminal; the build itself is what matters here
    doCheck = false;
  };
in
{
  home.packages = [ pdfterm ];
}
