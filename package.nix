{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  makeBinaryWrapper,
  pkg-config,
  pcre2,
  brotli,
  bzip2,
  gzip,
  lz4,
  xz,
  zstd,
  versionCheckHook,
}:

let
  version = "16.0.0";
in
rustPlatform.buildRustPackage {
  pname = "ripgrep";
  inherit version;

  src = fetchFromGitHub {
    owner = "BurntSushi";
    repo = "ripgrep";
    rev = version;
    hash = "sha256-EW+k5vMcWYUdaTKpcyZcXj9DgIfsiesuJPrOD+5O/O8=";
  };

  cargoHash = "sha256-jq74hAlDGhkKHKkiLezAwnR0UDKc7Ydt3KYdMajagz4=";

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [ pcre2 ];

  buildFeatures = [ "pcre2" ];

  # why: without the program for a format, `rg -z` reads the compressed bytes and reports no match
  postInstall = ''
    wrapProgram $out/bin/rg --suffix PATH : ${
      lib.makeBinPath [
        brotli
        bzip2
        gzip
        lz4
        xz
        zstd
      ]
    }
    $out/bin/rg --generate man >rg.1
    installManPage rg.1
    installShellCompletion --cmd rg \
      --bash <($out/bin/rg --generate complete-bash) \
      --fish <($out/bin/rg --generate complete-fish) \
      --zsh <($out/bin/rg --generate complete-zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = with lib; {
    description = "Fast line-oriented search tool (grep replacement)";
    homepage = "https://github.com/BurntSushi/ripgrep";
    changelog = "https://github.com/BurntSushi/ripgrep/releases/tag/${version}";
    license = with licenses; [
      unlicense
      mit
    ];
    mainProgram = "rg";
  };
}
