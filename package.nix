{
  buildGleamApplication,
  gleam,
  rebar3,
  beamPackages,
}:

buildGleamApplication {
  pname = "jcsure";
  version = "0.0.1";
  src = ./.;
  inherit gleam rebar3;
  erlangPackage = beamPackages.erlang;
}
