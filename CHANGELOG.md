## [5.3.0] - 2026-12-08
### Added
- bundles: cve-report target checks every bundle SBOM against the vulnerability database and writes
  one report per bundle into deploy/doc; the OS packages stay out, Yocto cve-check covers them, and
  the CI template .bundle-cve-report runs the target
- docker/common: Grype 0.122.1 for the cve-report target
- bundles: TQEM_SBOM_CONTACT_EMAIL, TQEM_SBOM_MANUFACTURER and TQEM_SBOM_MANUFACTURER_URL name
  who to report a vulnerability to; the sbom target aborts without an address or a URL

### Changed
- docker/common: the Python library tqem v1.1.0

## [5.2.0] - 2026-11-30
### Added
- bundles: sbom target merges the app SBOMs of a bundle with the core image SBOM into one CycloneDX
  file below deploy/doc, the aarch64 image ships the core image SBOM and the CI template
  .build-bundle-sbom runs the target
- docker/common: the Python library tqem v1.0.0 and squashfs-tools for the sbom target
- go-mod apps: the Go SBOM lists the license of each module, taken from the go-licenses manifest
- tests: shell unit test for the SBOM handling of yarn-push

### Changed
- apps: the app SBOM is deployed below doc/ instead of shipping inside the empkg
- ci: base CI templates v4.1.0

### Fixed
- apps: a frontend without a software bill of materials no longer breaks yarn-push, the build warns
  and continues

## [5.1.2] - 2026-11-28
### Added
- apps/service.mk: all service settings can be set in the app makefile before or after the include;
  settings with an empty value are left out of the service file; new SERVICE_GROUP and SERVICE_RESTART
- apps/service.mk: RUNTIME_RW_PATHS and RUNTIME_RO_PATHS grant the app access to files that other
  units create at runtime, RUNTIME_DEPENDS names these units

### Changed
- apps/package.mk: service file and manifest generation moved to service.mk and manifest.mk

## [5.1.1] - 2026-11-16
### Changed
- common/amd64: patch update for Node and Go
- em-build: update to v9.1.3
- Updated copyright license and file headers

## [5.1.0] - 2026-10-30
### Changed
- docker/amd64: update Go and golangci-lint
- docker/common: update nodejs and yarn

## [5.0.0] - 2026-10-28
### Added
- app and bundle producers place artifacts into a bin subfolder of the deploy tree, apps keep a flat
  compatibility symlink, preparing the unified deployment layout
- app build archives are placed into the src subfolder of the deploy tree
- new deploy-rc target deploys immutably into the release-candidates tree

### Changed
- package and bundle filenames use a stable latest token in snapshot pipelines; local and tag builds
  keep the version-bearing name and the latest symlink
- deps no longer builds the source archive, so the archive is only built where it is published;
  call the archive target to get it
- build jobs take the fetched dependencies from the CI cache; only pipelines that publish the
  source archive build from it
- the source archive of a snapshot pipeline is named <app>_latest.tar.gz, like the package
- ci: bump base CI ref to v4.0.2

### Fixed
- version.mk: a tag build takes its version from its own tag, even if the commit carries further
  tags

## [4.0.0] - 2026-10-22
### Added
- docker/README.md: list of the images with their purpose

### Changed
- Breaking changes in package.mk: App services run as an app user instead of root by default,
  set SERVICE_USER=root to keep root

## [3.2.2] - 2026-10-05
### Added
- common: Install and update TQ shell library (removed from base/ubuntu image)

## [3.2.1] - 2026-09-29
### Fixed
- common: TQ shell library back to 2.0.0, bundle builds no longer ask for the eg4xx bootloader

## [3.2.0] - 2026-09-29
### Changed
- common: Set GOPROXY so that go falls back to direct on any proxy error
- ci: Retry the image build jobs up to two times, so a dropped connection to the Go module proxy
  no longer turns the pipeline red
- apps: Cache the Go module zips, keyed by backend/go.sum, so go mod vendor runs without the
  network on a branch with unchanged dependencies
- common: Update TQ shell library to 2.1.1
- common/amd64: versions of the hand-installed tools are exposed as image labels
- ci: bump base CI ref to v4.0.2

## [3.1.1] - 2026-09-24
### Changed
- em-build: update to v9.0.8

## [3.1.0] - 2026-09-14
### Changed
- apps: Cache the yarn package store instead of frontend/node_modules
- apps: Write the CI cache only in the prepare job
- ci: bump base CI ref to v4.0.1

## [2.0.11] - 2026-08-25
### Changed
- em-build: update to v9.0.7

## [3.0.1] - 2026-08-17
### Changed
- em-build: update to v9.0.7

## [3.0.0] - 2026-08-10
### Added
- common: Install TQ shell library (removed from base/ubuntu image)

### Changed
- stable base apps: teridian-fw merged into teridiand
- Update base reference to v4.0.0
- common/amd64: Minor/Patch Updates
- Due to a minor update to gomock, the Go mocks need to be recreated
- A minor update to Yarn requires changes to yarn.lock and .yarnrc.yml

### Removed
- amd64: Removed obsolete gitleaks

## [2.0.10] - 2026-07-13
### Changed
- em-build: update to v9.0.5
- ci: bump base CI ref to v3.1.4

## [2.0.9] - 2026-07-06
### Added
- prepare.sh: Add argument for core subdirectory

## [2.0.8] - 2026-06-22
### Changed
- em-build: update to v9.0.4

## [2.0.7] - 2026-06-18
### Added
- common image now exports PUBLIC_TOOLCHAIN_DOCKER_TAG as an ENV variable so the image version is
  readable from inside a running container; amd64 and aarch64 inherit this via their common base

## [2.0.6] - 2026-06-12
### Fixed
- Prevent overriding the VERSION.txt file during emit-build

## [2.0.5] - 2026-06-11
### Changed
- ci: bump base CI ref to v3.1.2
- pin em-build to v9.0.3 so the aarch64 bootloader and SDK come from a fixed release instead of master snapshots

## [2.0.4] - 2026-06-08
### Added
- Add .SECONDEXPANSION to enable overwriting prerequisites

### Changed
- Simplified deployment behavior (again)
- Ensure that snapshots are deployed to a subdirectory derived from the branch
- apps/public/Makefile: archive target resolves git submodules into the working tree and re-enables
  --exclude-vcs so snapshot archives contain dependencies but no VCS metadata
- The target prerequisites have been improved based on the dependency trees

### Removed
- recursive Make commands
- Some make targets for intermediate steps were removed:
  backend-debug, backend-release, frontend-release, bundle-build, empkg-pack

## [2.0.3] - 2026-05-22
### Changed
- Ensure that snapshots are deployed to a subdirectory derived from the branch

## [2.0.2] - 2026-05-20
### Changed
- ci: Update base ci reference to v3.1.0
- amd64: Update Go from 1.25.10 to 1.26.3
- common: Add pyyaml to the venv

### Fixed
- base-latest: Update app versions

## [2.0.1] - 2026-05-15
### Changed
- ci: update base CI reference to v3.0.2
- Go: update to 1.25.10
- Node: update to 22.13.1
- libdeviceinfo: update to 1.9.0

## [2.0.0] - 2026-05-06
### Changed
- ci: update base CI reference to v3.0.0 (Ubuntu 24.04)
- amd64.Dockerfile: replace libcurl3-dev with libcurl4-openssl-dev for Ubuntu 24 compatibility
- amd64.Dockerfile: add libsoup-3.0-dev and libgupnp-1.6-dev to regular package install, remove Ubuntu 24 workaround
- docker: install Python tools (including python-gitlab) in venv with pinned versions for Ubuntu 24.04
- common.Dockerfile: install python3-venv for venv support

### Removed
- amd64.Dockerfile: remove temporary Ubuntu 24.04 noble apt-sources workaround

## [1.2.0] - 2026-04-23
### Added
- Add makefiles and ci/packages.yml entry point for building and publishing npm packages

### Changed
- Update golangci-lint to 2.11.4
- Introduce a default config for "go-lint" and "go-sec" Make targets, it can be overridden by a
  .golangci.yml file in the backend directory of the app repo or any directory up to root
- Simplify base inclusion

## [1.0.1] - 2026-04-10
### Changed
- Update core to v9.0.1

### Fixed
- apps/public/Makefile: Remove --exclude-vcs from archive target so .git is included in app
  archives, enabling git submodule update in bundle integration tests
- apps/public/Makefile: Move package.mk inclusion to prevent service files for apps without backend

## [v1.1.2] - 2026-04-02
### Changed
- base: update ci ref to v2.1.1
- base: downgrade docker tag to v2.1.1

## [v1.1.1] - 2026-04-02
### Fixed
- apps/public/Makefile: Remove --exclude-vcs from archive target so .git is included in app
  archives, enabling git submodule update in bundle integration tests

## [1.1.0] - 2026-04-01
### Changed
- Updated base reference and improved gitlab ci workflows

## [v1.0.0] - 2026-03-24
### Added
- Option to use internal toolchain extensions
- sbom feature for applications
- Add em-install-devel-cert.sh script
- Add link to latest empkg

### Changed
- ci: MR pipelines use isolated Docker image tag mr-${CI_MERGE_REQUEST_IID} to prevent cross-MR image overwrites
- Install python-gitlab in common base image
- Update Go to 1.25.5
- Update libdeviceinfo to 1.8.0
- Remove irrelevant variant handling of applications
- Apps are stored in the deploy folder instead of the artifacts folder
- Replace corepack-based yarn installation with direct binary download to ensure fixed yarn version regardless of project configuration
- ci: Remove obsolete artifacts handling
- Use 'main' as subfolder for 'master' deployments

### Fixed
- apps/public/Makefile: include frontend/test/ in snapshot archives by removing --exclude=test from archive target
- go-generate-code: fail if untracked files are present
- backend-go-mod.mk: ignore mocks for code coverage calculation
- Critial rauc update issue with the keyring
- Copy docker/usr/local in common docker image
- TQEM_GIT_REFERENCE: use symbolic-ref for branch determination
- frontend-yarn.mk: yarn-upgrade target
- package.mk: Prevent self-referential symlink when PKG_FILE equals PKG_LINK

### Removed
- frontend-yarn.mk: broken yarn-outdated target

## [v0.1.0] - 2025-08-18
### Added
- First toolchain release

