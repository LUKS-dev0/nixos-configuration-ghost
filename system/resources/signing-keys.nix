# SSH public keys used to sign git commits and tags (SSH signature format).
# Kept out of ssh-keys.nix on purpose: signing keys must never be in
# authorized_keys, so a compromised host cannot forge signed commits.
# One identity shared by every machine: ~/.ssh/id_ed25519_sign.
#
# NOTE: placeholder key for this sanitized copy — replace with a real key
# before deploying.
{
  user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLACEHOLDERSIGNING0000000000000000000000000000 user@example.com";
}
