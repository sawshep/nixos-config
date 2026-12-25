{ pkgs }:

let
  version = "162.0b5";
  unwrapped = pkgs.firefox-bin-unwrapped.override {
    generated = {
      inherit version;
      sources = [
        {
          locale = "en-US";
          arch = "linux-x86_64";
          url = "https://archive.mozilla.org/pub/firefox/releases/${version}/linux-x86_64/en-US/firefox-${version}.tar.xz";
          sha256 = "f49864a40ec3d92e54bf9aa6eb36a2fc63a51730549824ae5f4f7b5dd33deaa0";
        }
      ];
    };
  };
in
pkgs.wrapFirefox unwrapped { }
