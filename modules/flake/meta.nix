{ lib, ... }:
{
  options.meta = {
    username = lib.mkOption {
      type = lib.types.str;
      default = "dimasaf";
      description = "Primary user account name across hosts.";
    };

    gitName = lib.mkOption {
      type = lib.types.str;
      default = "dimasaf";
      description = "Git commit author name.";
    };

    gitEmail = lib.mkOption {
      type = lib.types.str;
      default = "dimasaf.ico@gmail.com";
      description = "Git commit author email.";
    };
  };
}
