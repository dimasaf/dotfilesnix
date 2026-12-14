{ lib, ... }:
{
  options.meta = {
    username = lib.mkOption {
      type = lib.types.str;
      default = "dimasaf";
      description = "Primary user account name across hosts.";
    };
  };
}
