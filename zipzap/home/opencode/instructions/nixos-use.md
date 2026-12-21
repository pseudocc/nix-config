# NixOS usage (`nixos-use`)

This workstation runs **NixOS** and uses **Home Manager**. Don't probe for Debian, Fedora, or Homebrew package managers to fix a missing tool. Don't assume tools or libraries live under `/usr/bin` or `/usr/lib`.

- Start with tools already available in the active project environment. When a tool or Python import matters, check for that exact command or import once; don't try a series of package managers or interpreter variants.
- Use `rg --files` or `find` for file discovery. Do not add or require `fd` or `yq-go`. Use existing JSON tools or Python's standard library where appropriate; don't treat general YAML as JSON.
- If a dependency is genuinely needed, prefer the project's pinned Nix or devenv environment. For YAML in Python, use an environment that includes PyYAML rather than `pip --user`, changing system Python in place, or searching `/nix/store` for a library. If the right environment isn't available, report the missing dependency instead of guessing.
- Do not edit `/etc/nixos` or activate a system or Home Manager configuration without explicit authorization for that operation. Work in the current repository unless directed elsewhere.
