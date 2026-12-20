This is a Gentoo ebuild repository (overlay) with `masters = gentoo` and thin
Manifests. Follow `CONTRIBUTING.md` for commit messages, ebuild style, patch
naming and binary packages.

When bumping a package:
- Copy the latest ebuild to the new version; don't edit the old one.
- Never copy from a live (`-9999`) ebuild. If the bump changes dependencies,
  carry them over to the live ebuild in a separate commit
  (`chore(<cat>/<pn>): update 9999 dependencies for <new>`).
- Keep keywords as testing (`~arch`); `-bin` packages keep `-*` and only list
  the arches upstream ships.
- Regenerate the Manifest with `pkgdev manifest` and check with
  `pkgcheck scan --exit error,warning,style -- <cat>/<pn>`; it must pass.
- Keep using existing patches under their current names; patch paths use a
  literal version, not `${P}`.
- Touch one package per commit.

Version detection and automated bumps are configured in
`.github/autobump/`, see its `README.md`.
