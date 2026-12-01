{ inputs, ... }:
{
  imports = [ inputs.maccel.nixosModules.default ];

  hardware.maccel = {
    enable = true;
    enableCli = true;

    parameters = {
      mode = "linear";

      # common
      sensMultiplier = 1.0;
      yxRatio = 1.0;
      inputDpi = 1200.0;
      angleRotation = 0.0;

      # linear curve
      acceleration = 0.3;
      offset = 2.0;
      outputCap = 2.0;
    };
  };

  users.groups.maccel.members = [ "champi" ];
}
