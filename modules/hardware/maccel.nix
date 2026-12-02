{ inputs, ... }:
{
  imports = [ inputs.maccel.nixosModules.default ];

  hardware.maccel = {
    enable = true;
    enableCli = true;

    parameters = {
	  mode = "synchronous";

      # Common
      sensMultiplier = 0.9;
      yxRatio = 0.9;
      inputDpi = 1600.0;
      angleRotation = 0.0;

      # Synchronous
      gamma = 1.0;
      smooth = 0.7;
      motivity = 1.6;
      syncSpeed = 5.0;

      # Natural
      decayRate = 0.3;
      limit = 1.5;

      # Linear
      acceleration = 0.3;
      outputCap = 2.0;

      offset = 3.0;
    };
  };

  users.groups.maccel.members = [ "champi" ];
}
