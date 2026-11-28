{
  lib,
  rustPlatform,
  fetchFromGitHub,
  asciidoctor,
  installShellFiles,
  pcre2,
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
    asciidoctor
    installShellFiles
  ];

  buildInputs = [ pcre2 ];

  buildFeatures = [ "pcre2" ];

  postInstall = ''
    installManPage $releaseDir/build/ripgrep-*/out/rg.1
    installShellCompletion $releaseDir/build/ripgrep-*/out/rg.{bash,fish}
    installShellCompletion --zsh $releaseDir/build/ripgrep-*/out/_rg
  '';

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
