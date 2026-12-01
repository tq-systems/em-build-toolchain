# Scripts

Scripts copied to /usr/local/bin of every image. The Python tools come from the library tqem, which
the common image installs into the venv, see docker/common.Dockerfile.

| Script | Purpose |
|---|---|
| bundle-cve-report.sh | Checks the bundle SBOMs against the vulnerability database, run by the cve-report target |
| git-helper.sh | Git helper functions for the build scripts |
