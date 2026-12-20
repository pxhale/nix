{ config, ... }:

{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Phoenix Hale";
        email = "phoenix.hale.dev@gmail.com";
      };
    };
  };
}
