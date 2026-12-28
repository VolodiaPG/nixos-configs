# An add-on for hosts with a GNOME desktop.
{ lib, ... }:
let
  on = lib.mkDefault true;
in
{
  my = {
    apps.enable = on;
    gnome.enable = on;
  };
}
