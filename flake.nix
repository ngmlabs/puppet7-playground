{
  description = "Puppet 7 playground dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        # Helper scripts for Docker-based Puppet workflow
        puppet-up = pkgs.writeShellScriptBin "puppet-up" ''
          echo "Starting Puppet playground container..."
          docker run -d --privileged \
            -v "''${PWD}":/etc/puppetlabs/code/environments/playground \
            --name puppet-playground \
            almalinux/9-init
          echo "Installing Puppet agent..."
          docker exec puppet-playground bash -c \
            "yum install -y http://yum.puppetlabs.com/puppet-release-el-9.noarch.rpm && yum install -y puppet-agent"
          echo "Ready! Use 'puppet-apply' to run manifests."
        '';

        puppet-apply = pkgs.writeShellScriptBin "puppet-apply" ''
          docker exec -w /etc/puppetlabs/code/environments/playground \
            puppet-playground \
            /opt/puppetlabs/bin/puppet apply --test --environment=playground manifests/site.pp
        '';

        puppet-shell = pkgs.writeShellScriptBin "puppet-shell" ''
          docker exec -ti puppet-playground bash
        '';

        puppet-down = pkgs.writeShellScriptBin "puppet-down" ''
          docker stop puppet-playground 2>/dev/null
          docker rm puppet-playground 2>/dev/null
          echo "Container removed."
        '';

        puppet-lint-docker = pkgs.writeShellScriptBin "puppet-lint-docker" ''
          docker exec puppet-playground \
            /opt/puppetlabs/bin/puppet parser validate \
            /etc/puppetlabs/code/environments/playground/manifests/site.pp
        '';
      in
      {
        devShells.default = pkgs.mkShell {
          name = "puppet7-playground";

          packages = [
            # Container workflow
            pkgs.docker
            pkgs.docker-compose

            # Linting (local)
            pkgs.puppet-lint
            pkgs.yamllint
            pkgs.shellcheck
            pkgs.jq

            # Puppet Docker helpers
            puppet-up
            puppet-apply
            puppet-shell
            puppet-down
            puppet-lint-docker
          ];

          shellHook = ''
            export DOCKER_API_VERSION=1.43
            echo "🧸 Puppet 7 playground"
            echo ""
            echo "Commands:"
            echo "  puppet-up          - Start container & install Puppet"
            echo "  puppet-apply       - Run puppet apply in container"
            echo "  puppet-shell       - Open a shell in the container"
            echo "  puppet-lint-docker - Validate manifests in container"
            echo "  puppet-down        - Stop & remove container"
            echo ""
            echo "Local linting:"
            echo "  puppet-lint manifests/"
            echo "  yamllint data/"
            echo ""
          '';
        };
      }
    );
}
