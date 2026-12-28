let
  publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH7eU7+cUxzOuU3lfwKODvOvCVa6PM635CwP66Qv05RT volodia.parol-guarino@proton.me";
in
{
  "envvars.age".publicKeys = [ publicKey ];
  "samba-user-password.age".publicKeys = [ publicKey ];
  "cachix-token.age".publicKeys = [ publicKey ];
  "fizzy-env.age".publicKeys = [ publicKey ];
  "access-token.age".publicKeys = [ publicKey ];
  "hetzner-token.age".publicKeys = [ publicKey ];
  "hetzner-data-encryption-key.age".publicKeys = [ publicKey ];
  "hashed-password.age".publicKeys = [ publicKey ];
  "tailscale-k8s-operator.age".publicKeys = [ publicKey ];
}
