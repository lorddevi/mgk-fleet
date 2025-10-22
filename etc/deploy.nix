# /etc/deploy.nix
#
# This is the main entrypoint for deploy-rs.
# It defines default settings and dynamically imports all nodes
# from the library function.

{
  # This file is evaluated by deploy-rs, which passes `inputs` automatically.
  inputs, ...
}:

let
  # Import the function that generates our nodes.
  mkNodes = import ../lib/deployment.nix;
in
{
  # Define default settings for all nodes.
  defaults = {
    sshUser = "root";
    magicRollback = true;
  };

  # Generate the nodes from our hosts directory and flake outputs.
  nodes = mkNodes { inherit inputs; };
}
