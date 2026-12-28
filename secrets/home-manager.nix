{ config, ... }:
{
  # Paths to public keys that can decrypt the secrets.
  age.identityPaths = [
    "/persistent/home/volodia/.ssh/id_ed25519"
    "/home/volodia/.ssh/id_ed25519"
    "/Users/volodia/.ssh/id_ed25519"
  ];

  age.secrets = {
    envvars = {
      file = ./envvars.age;
      mode = "400";
      path = "${config.home.homeDirectory}/.envvars.sh";
    };
  };
}
