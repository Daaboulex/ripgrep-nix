{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pcre2,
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

  nativeBuildInputs = [ installShellFiles ];

  buildInputs = [ pcre2 ];

  buildFeatures = [ "pcre2" ];

  postInstall = ''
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
