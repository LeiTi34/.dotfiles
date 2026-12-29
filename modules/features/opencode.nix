{ config, inputs, lib, ... }:
{
  flake-file.inputs.opencode = {
    url = lib.mkDefault "github:anomalyco/opencode/v2.7.0";
    # The input's own nixpkgs has bun 1.4.2; opencode needs ^1.4.4, otherwise the
    # compiled CLI fails at start ("Export named 'extension' not found in
    # module 'ws'").
    inputs.nixpkgs.follows = "nixpkgs-unstable";
  };

  flake.homeModules.opencode =
    { pkgs, lib, ... }:
    let
      upstream = inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system};

      # Upstream's nix/hashes.json lags behind its releases. The hash also
      # depends on the bun version, so it changes with nixpkgs-unstable.
      opencode = upstream.opencode.override {
        node_modules = upstream.opencode.node_modules.override {
          hash = "sha256-9CszY6RA5YdjsyziL94ul8xabGUEaS/1MNjHub4s2pQ=";
        };
      };

      cli = opencode.overrideAttrs (old: {
        # The channel name decides where the daemon registers. Upstream's nix build
        # says "prod" (service-prod.json); released CLIs resolve "latest"
        # (service.json), where the existing service config lives.
        env = old.env // {
          OPENCODE_CHANNEL = "latest";
        };
        # Bun's ResolveMessage is not an Error instance. Missing optional
        # plugin entrypoints must still fall through to the next candidate.
        postPatch = (old.postPatch or "") + ''
          substituteInPlace packages/plugin/src/host.ts \
            --replace-fail 'return error instanceof Error && "code" in error' 'return typeof error === "object" && error !== null && "code" in error'
        '';
        # Only `opencode`: drop upstream's opencode2 alias and its completions.
        postInstall = old.postInstall + ''
          rm $out/bin/opencode2 \
            $out/share/bash-completion/completions/opencode2.bash \
            $out/share/fish/vendor_completions.d/opencode2.fish \
            $out/share/zsh/site-functions/_opencode2
        '';
      });

      desktop = (upstream.opencode-desktop.override {
        opencode = cli;
      }).overrideAttrs (old: {
        # Find the service where the CLI above registers it; upstream's nix build
        # points the app at service-prod.json.
        env = old.env // {
          OPENCODE_RUNE_SERVICE_FILE = "service.json";
        };
        # The Zig build of libghostty-vt runs next to the Rust crates and takes
        # longer than its 600 s limit on a loaded laptop.
        postPatch = old.postPatch + ''
          substituteInPlace crates/terminal/build.rs --replace-fail \
            'ZIG_BUILD_TIMEOUT: Duration = Duration::from_secs(600)' \
            'ZIG_BUILD_TIMEOUT: Duration = Duration::from_secs(3600)'
          # Cargo 1.100 nests OUT_DIR one level deeper (build/<crate>/<hash>/out);
          # the locales have to land in target/<triple>/release/i18n.
          substituteInPlace crates/opencode-i18n/build.rs --replace-fail \
            'out.ancestors().nth(3)' 'out.ancestors().nth(4)'
        '';
        # nixpkgs' cargo hook demands a system AWS-LC, which upstream doesn't pass
        # in; build the vendored one.
        preBuild = ''
          unset AWS_LC_SYS_USE_SYSTEM
        '' + old.preBuild;
      });
    in
    {
      home.packages = [
        cli
        desktop
      ];

      xdg.configFile."opencode" = {
        source = ../../configs/opencode/.config/opencode;
        recursive = true;
      };

      # Not in configs/opencode: the Arch machine stows that folder too.
      xdg.configFile."opencode/AGENTS.md".text = ''
        # Environment

        - The system runs NixOS. Programs that aren't installed can be run
          without installing them: `nix run nixpkgs#<program> -- <args>`.

        # Subagents and parallel work

        Delegate by default. Keep the main session's context for decisions, edits
        and talking to the user; reading, searching and researching go to subagents.

        - Investigation that takes more than two or three reads, greps or shell
          lookups goes to an `explore` subagent: where something is defined, how a
          code path works, what an API, config, log or diff contains. Ask it for
          the answer (files, lines, a short summary), not raw output.
        - Research and multi-step work that isn't plain reading goes to `general`:
          reading upstream source or docs, comparing versions, trying commands in
          /tmp/opencode, drafting an isolated change.
        - Split the task before starting. Independent parts (several issues,
          repos, components, questions) each get their own subagent, launched in
          one message so they run in parallel. Use `background` for results you
          don't need right away, and keep working in the meantime.
        - In Plan mode, explore with subagents first and plan from their results.
          There, subagents only read and research; they don't modify files.
        - A subagent sees nothing of this session: give it the goal, absolute
          paths, what is already known, constraints and the shape of the answer.
        - Batch independent tool calls into one message instead of one per turn.
        - Work directly only when the answer is one or two tool calls away or the
          step depends on the previous result.
      '';
    };

  flake.modules.nixos.opencode = {
    imports = [ config.flake.modules.nixos.claude-code ];

    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.opencode
    ];
  };
}
