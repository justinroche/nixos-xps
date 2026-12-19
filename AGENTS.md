## Workflow

- Nix is formatted with `alejandra .` and validated with `nix flake check`.
- Docs state what the system is and why a decision was made. They never restate a value that lives in Nix, a script or an app: name where it lives instead. Keep them concise, consistent with the depth already present.
- Do not run `nixos-rebuild`, `git commit`, `git push`, or destructive or system-altering commands without confirmation.
- If unable to edit in place, clone the repo (attach it to the session first if needed), copy the files to a working directory, make targeted edits, and deliver the full replacement files in a zip that mirrors the repo layout.

## Conventions

- `hardware-configuration.nix` is generated; probably don’t edit.
- Preserve the split boot layout: `/boot` is ext4 and `/boot/efi` is the shared Windows ESP.
- Keep user, host, locale, canonical path, and other environment values in `environment.nix`; derive related paths there where practical.
- Where possible, substantial config text belongs in a dedicated file/directory.
- Write Markdown with one source line per paragraph; do not wrap paragraphs.
