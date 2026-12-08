# Introduction
Here are the Makefiles for the bundle projects. First, the minimum requirements for a Makefile
from a bundle project are shown, then the individual files are described in more detail.

# Bundle project
## Mandatories
From make's point of view, only the include command is required to be able to build a bundle
from a bundle project:

    include /opt/energy-manager/bundles/Makefile

## Example

Example of a simple bundle Makefile:

    BUNDLE_NAME = my-bundle

    include /opt/energy-manager/bundles/Makefile

If the VERSION is removed, git information will be used for creating it.
See `common/public/README.md` for further information.

## Build command

    make prepare && make all

# Files
## Makefile
This is the entrypoint of a Makefile in a bundle project, it includes more Makefiles provided
by the toolchain and described below.

The following keys have a default value, but they are typically overridden from the bundle project:

| Key                 | Default value                    | Description                |
|---------------------|----------------------------------|----------------------------|
| DEVEL_BUNDLE_NAME   | (Derived from project directory) | Name of development bundle |
| RELEASE_BUNDLE_NAME | (Derived from project directory) | Name of release bundle     |
| VERSION             | (Derived from git)               | Bundle version             |

## build.mk
This Makefile provides the bundle build. The variable EMIT_BUNDLE_COMPRESSION enables the bundle
compression feature. If enabled the built-in apps are compressed to a mountable squashfs image
inside the root file system. The root file system as a whole is then compressed as well.

### Disable Firewall
By setting the TQEM_BUNDLE_DISABLE_FIREWALL variable to 'true', the em-firewall service can be disabled.

## sbom.mk
The sbom target merges the app SBOMs of each bundle below deploy/bin with the core image SBOM into
one CycloneDX file per bundle, with the layers bundle, apps and operating system. It creates no
SBOM itself and runs after the build target.

An app deploys its SBOM below doc/ instead of shipping it inside the package, so the build target
copies the SBOMs of the apps of the bundle specs into artifacts/app-sboms. Their doc folder comes
from the package URL of the specs, read below TQEM_BASE_DEPLOY_PATH, so the copy follows wherever
the bundle takes its apps from. Each bundle names the apps it installs, so one directory serves
several bundles. An app whose SBOM is missing is listed in the output and in the property
emos.apps_without_sbom.

Like the app packages the folder is a directory target: it is filled once and a further build
reuses it. Delete it to collect the SBOMs again.

    make build sbom

| Key                        | Default value                                    | Description                                                 |
|----------------------------|--------------------------------------------------|-------------------------------------------------------------|
| TQEM_CORE_IMAGE_SBOM_FILE  | SBOM next to the core image in the aarch64 image | Core image SBOM to merge                                    |
| TQEM_APP_SBOM_PATH         | artifacts/app-sboms                              | Folder of the collected app SBOMs                           |
| TQEM_SBOM_PURL_EXCLUDES    | (empty)                                          | Leave out components whose purl contains one of these texts |
| TQEM_SBOM_OUTPUT_PATH      | deploy/doc                                       | Folder of the merged SBOM files                             |
| TQEM_SBOM_CONTACT_EMAIL    | (empty)                                          | Address for vulnerability reports                           |
| TQEM_SBOM_MANUFACTURER     | (empty)                                          | Organisation that makes the bundle                          |
| TQEM_SBOM_MANUFACTURER_URL | (empty)                                          | Website of that organisation                                |

BSI TR-03183-2 makes the creator of the document mandatory, so the sbom target aborts without an
address or a URL. The three keys have no default here, because the bundle belongs to whoever
builds it. Set them in the bundle Makefile:

    TQEM_SBOM_CONTACT_EMAIL = productsecurity@example.com
    TQEM_SBOM_MANUFACTURER = Example GmbH
    TQEM_SBOM_MANUFACTURER_URL = https://example.com

They end up in metadata.manufacturer of the merged document and on the three layer components,
because the same organisation delivers the bundle, the apps and the operating system.

To merge with a locally built core image, point TQEM_CORE_IMAGE_SBOM_FILE to its
em-image-core-<machine>.sbom-cyclonedx_merged.json.

The package server packages.tq-group.com carries the packages without a doc folder. An app a
bundle takes from there has no SBOM to merge and is listed under emos.apps_without_sbom. The
merged SBOM of such a bundle covers the operating system and the apps from the deploy tree.

### cve-report
The cve-report target reads every merged SBOM below deploy/doc and writes one report per bundle
next to it, named <bundle>-vulnerabilities.json. It runs after the sbom target and needs network
access.

    make build sbom cve-report

The scanner is Grype. It updates its database first and prints the state of that database, so
every report says what it was checked against. A database older than GRYPE_DB_MAX_ALLOWED_BUILT_AGE
fails the run instead of producing a report against stale data.

The report covers the Go modules and the npm packages of the apps. The operating system stays
out: GRYPE_MATCH_STOCK_USING_CPES is false, so components without a language specific matcher are
not matched by their CPE. The cve-check of Yocto covers those packages and knows which patches
the recipes apply, which the CPE match cannot see.

Two gaps remain. The C apps link their libraries dynamically and carry the text 'dynamically
linked' instead of a version, so no match is possible for them. Apps without a frontend SBOM are
missing from the input in the first place, the merged SBOM names them under
emos.apps_without_sbom.
