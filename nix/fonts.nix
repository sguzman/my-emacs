{ pkgs }:
let
  python = pkgs.python3.withPackages (ps: [ ps.fonttools ]);
  font = pkgs.runCommand "my-emacs-mono" { nativeBuildInputs = [ python ]; } ''
    python3 ${../fonts/remap.py} ${pkgs.monaspace.static} "$out/share/fonts"
    mkdir -p "$out/share/doc/my-emacs-mono"
    cp ${../fonts/OFL.txt} "$out/share/doc/my-emacs-mono/OFL.txt"
  '';
  config = pkgs.writeText "my-emacs-fonts.conf" ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
      <dir>${font}/share/fonts</dir>
      <dir>${pkgs.nerd-fonts.symbols-only}/share/fonts</dir>
      <cachedir prefix="xdg">fontconfig</cachedir>
    </fontconfig>
  '';
  check = pkgs.runCommand "my-emacs-fonts-check" {
    nativeBuildInputs = [ pkgs.fontconfig python ];
  } ''
    export HOME="$TMPDIR/home" XDG_CACHE_HOME="$TMPDIR/cache" FONTCONFIG_FILE=${config}
    mkdir -p "$HOME" "$XDG_CACHE_HOME"
    python3 - <<'PY'
    import subprocess
    from pathlib import Path
    from fontTools.ttLib import TTFont

    cases = [
        ("regular", 400, "regular", "roman"),
        ("bold", 700, "bold", "roman"),
        ("italic", 400, "regular", "italic"),
        ("bolditalic", 700, "bold", "italic"),
    ]
    for name, weight, pattern_weight, slant in cases:
        pattern = f"My Emacs Mono:weight={pattern_weight}:slant={slant}"
        path = Path(subprocess.check_output(
            ["fc-match", "-f", "%{file}", pattern], text=True
        ))
        assert str(path).startswith("${font}/share/fonts/"), path
        assert path.stem == name, path
        with TTFont(path) as face:
            assert face["OS/2"].usWeightClass == weight
            assert face["name"].getDebugName(1) == "My Emacs Mono"
    PY
    touch "$out"
  '';
in {
  inherit font config check;
}
