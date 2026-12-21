{
  description = "NUS Beamer theme";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems = f:
        nixpkgs.lib.genAttrs systems
          (system: f nixpkgs.legacyPackages.${system});

      name = "beamerthemenus";
    in
    {
      packages = forAllSystems (pkgs:
        let
          tex = pkgs.texliveBasic.withPackages (ps: with ps; [
            beamer
            hypdoc
            fancyvrb
            latexmk
            ltxfileinfo
            mdframed
            needspace
            zref
          ]);

          theme = pkgs.stdenvNoCC.mkDerivation {
            pname = name;
            version = "2.0.0";

            doCheck = true;

            outputs = [ "out" "tex" "texdoc" "texsource" ];

            src = self;

            nativeBuildInputs = [
              tex
            ] ++ (with pkgs; [
              gnumake
              bash
              zip
              findutils
            ]);

            passthru.tlDeps = ps: [
              ps.beamer
            ];

            buildPhase = ''
              runHook preBuild
              make V=1 all
              runHook postBuild
            '';

            checkPhase = ''
              runHook preCheck

              pkg_version=$(make -s --no-print-directory version)
              pkg_version="''${pkg_version#v}"

              if [ "$pkg_version" != "$version" ]; then
                echo "Version mismatch. flake=$version, dtx=$pkg_version" >&2
                exit 1
              fi

              runHook postCheck
            '';

            installPhase = ''
              runHook preInstall

              install -Dm644 build/${name}.sty \
                "$tex/tex/latex/${name}/${name}.sty"

              find src/assets -type f | while read -r file; do
                install -Dm644 "$file" "$tex/tex/latex/${name}/''${file#src/}"
              done

              install -Dm644 src/${name}.dtx \
                "$texsource/source/latex/${name}/${name}.dtx"

              install -Dm644 build/${name}.pdf \
                "$texdoc/doc/latex/${name}/${name}.pdf"

              mkdir -p "$out"

              runHook postInstall
            '';
          };
        in
        {
          default = theme;

          texlive = pkgs.texliveBasic.withPackages (_: [
            theme
          ]);
        });
    };
}
