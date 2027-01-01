# SSH public keys of all machines, applied to every host's user via
# system/modules/base. Add a machine's pubkey here once and every host
# (including freshly reinstalled ones) accepts it after rebuild.
#
# NOTE: placeholder keys for this sanitized copy — replace with real keys
# (ssh-keygen -t ed25519) before deploying.
{
  desktop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLACEHOLDERDESKTOP000000000000000000000000000000 user@desktop";
  server = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLACEHOLDERSERVER0000000000000000000000000000000 user@server";
  laptop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLACEHOLDERLAPTOP0000000000000000000000000000000 user@laptop";
  # phone (Termux)
  phone = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLACEHOLDERPHONE00000000000000000000000000000000 user@phone";
}
