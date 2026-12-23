# citadel-nix

A Nix flake for [Citadel](https://github.com/everydaythingssoftware/citadel),
the ebook library manager for Calibre libraries. It repackages upstream's
official `.deb` release for x86_64 Linux and follows new stable releases
automatically.

This packaging is unofficial. Report Citadel bugs upstream and packaging
problems here.

## Install Citadel

Add the flake as an input:

```nix
inputs.citadel = {
  url = "github:Huaiyuan-Jing/citadel-nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Then install the package, for example on NixOS:

```nix
environment.systemPackages = [inputs.citadel.packages.x86_64-linux.default];
```

To try Citadel without installing it, run
`nix run github:Huaiyuan-Jing/citadel-nix`.

The flake also provides `overlays.default`, which adds `pkgs.citadel`.

## How this flake follows upstream

A scheduled workflow checks upstream's latest stable release every six hours.
When there is a new release, the workflow updates `source.json`, builds the
package, and commits only if the build succeeds. It ignores nightly builds.

Run `nix flake update citadel` in your configuration to get the new version.

Citadel's built-in updater cannot replace a package in the Nix store. Turn off
automatic update checks in Citadel's settings.

## If you sync your library between devices

Citadel switches a library's `metadata.db` to SQLite's write-ahead log and
keeps recent changes in `metadata.db-wal`, even after it quits. A sync tool
that skips this file sends other devices an outdated library.

After you close Citadel, fold the changes back before the library syncs:

```sh
sqlite3 metadata.db 'PRAGMA journal_mode = DELETE;'
```
