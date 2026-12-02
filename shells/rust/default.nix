# shells/rust/default.nix
# =======================
#
# Copying
# -------
#
# Copyright (c) 2025 universe/config authors and contributors.
#
# This file is part of the *universe/config* project.
#
# *universe/config* is a free software project. You can redistribute it
# and/or modify it following the terms of the MIT License.
#
# This software project is distributed *as is*, WITHOUT WARRANTY OF ANY KIND;
# including but not limited to the WARRANTIES OF MERCHANTABILITY, FITNESS FOR A
# PARTICULAR PURPOSE and NONINFRINGEMENT.
#
# You should have received a copy of the MIT License along with
# *universe/config*. If not, see <http://opensource.org/licenses/MIT>.
#
{
  # Flake's library as well as the libraries available from the flake's
  # inputs.
  lib,
  # Flake's inputs.
  inputs,
  # The namespace of the flake. See `snowfall.namespace`.
  namespace,
  # An instance of `pkgs` with the overlays and other packages.
  pkgs,
  mkShell,
  ...
}: let
  shell = builtins.baseNameOf (builtins.getEnv "SHELL");
  fastfetch_cfg = pkgs.writeText "fastfetch.jsonc" (
    lib.universe.shells.mkFastFetchConfig
    "A Rust development environment."
    [
      {
        name = "Cargo";
        description = "The Rust package manager.";
      }
      {
        name = "Clippy";
        description = "A bunch of lints to catch common mistakes and improve your Rust code.";
      }
      {
        name = "Git";
        description = "A distributed version control system that tracks versions of files.";
      }
      {
        name = "Rust";
        description = "A systems programming language that runs blazingly fast, prevents segfaults, and guarantees thread safety.";
      }
      {
        name = "rust-analyzer";
        description = "A Rust compiler front-end for IDEs.";
      }
      {
        name = "rustfmt";
        description = "A tool for formatting Rust code according to style guidelines.";
      }
    ]
  );
in
  mkShell {
    env = {
      RUST_BACKTRACE = "1";
    };

    nativeBuildInputs = with pkgs; [
      pkg-config
    ];

    packages = with pkgs;
      [
        cargo
        clippy
        git
        rust-analyzer
        rustc
        rustfmt

        fastfetch
      ]
      ++ (lib.optional (shell != "") pkgs.${shell});

    name = "rust";
    shellHook = ''
      fastfetch --config "${fastfetch_cfg}"

      export PS1="[''${name}]$ "
      if [ "${shell}" ]
      then
        export SHELL="$(which ${shell})"
        exec ''${SHELL}
      fi
    '';
  }
