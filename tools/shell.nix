# The host's tools for tools/box.sh: Node for the tools, Python for the dev
# servers, and Playwright's build of Chromium with fonts for the smoke check.
# Pinned by the host's own nixpkgs.
{ pkgs ? import <nixpkgs> { } }:
let
  browsers = pkgs.playwright-driver.browsers.override { withFirefox = false; withWebkit = false; };
in
pkgs.mkShell {
  packages = [ pkgs.nodejs_22 pkgs.python3 ];
  FONTCONFIG_FILE = pkgs.makeFontsConf {
    fontDirectories = [ pkgs.inter pkgs.noto-fonts pkgs.noto-fonts-color-emoji pkgs.dejavu_fonts ];
  };
  shellHook = ''
    export CHROME=$(echo ${browsers}/chromium-*/chrome-linux64/chrome)
  '';
}
