# Merges the app SBOMs of every bundle in the deploy tree with the core image SBOM into one
# CycloneDX file per bundle. Run it after the build target.

# TQEM_MACHINE names the device (e.g. em4xx), the path below needs its Yocto machine (em-aarch64)
SBOM_MACHINE = $(shell tqem-device.sh machine ${TQEM_MACHINE})

# The aarch64 image ships the SBOM of its core image next to it. Point the variable to another
# file to merge with a different core image, e.g. a locally built snapshot.
TQEM_CORE_IMAGE_SBOM_FILE ?= /opt/energy-manager/emit/${SBOM_MACHINE}/em-image-core-${SBOM_MACHINE}.sbom-cyclonedx_merged.json
# Components whose purl contains one of these space separated texts are left out
TQEM_SBOM_PURL_EXCLUDES ?=
TQEM_SBOM_OUTPUT_PATH ?= ${TQEM_DEPLOY_DOC_PATH}
# The app SBOMs are a build input, not an artifact of the bundle, so they stay out of deploy
TQEM_APP_SBOM_PATH ?= ${TQEM_ARTIFACTS_PATH}/app-sboms

# Whoever finds a vulnerability in a bundle needs an address to report it to, which BSI TR-03183-2
# makes mandatory. The bundle belongs to whoever builds it, so TQEM_SBOM_CONTACT_EMAIL,
# TQEM_SBOM_MANUFACTURER and TQEM_SBOM_MANUFACTURER_URL get no value here and the bundle Makefile
# sets them. They stay undefined on purpose: an empty '?=' would count as a definition and the
# internal toolchain, which includes this file first, could no longer set them.

# Apps deploy their SBOM below doc/ instead of shipping it inside the package, the library copies
# them out of the mounted deploy tree. It hangs on the build, because only there the bundle specs
# of this bundle are set. Like the app packages it is a directory target, so a second build reuses
# what is there.
build: ${TQEM_APP_SBOM_PATH}

${TQEM_APP_SBOM_PATH}:
	tqem-fetch-app-sboms --bundle-spec '${BASE_SPEC}' ${EMIT_OPTIONS} \
		--output-dir '${TQEM_APP_SBOM_PATH}'

sbom:
	tqem-bundle-sbom --bundle-dir '${TQEM_DEPLOY_BIN_PATH}' \
		--bundle-name '${BUNDLE_NAME}' \
		--app-sbom-dir '${TQEM_APP_SBOM_PATH}' \
		--core-image-sbom '${TQEM_CORE_IMAGE_SBOM_FILE}' \
		--output-dir '${TQEM_SBOM_OUTPUT_PATH}' \
		--work-dir '${TQEM_TMP_PATH}/sbom' \
		$(foreach text,${TQEM_SBOM_PURL_EXCLUDES},--exclude-purl '${text}') \
		$(if ${TQEM_SBOM_CONTACT_EMAIL},--contact-email '${TQEM_SBOM_CONTACT_EMAIL}') \
		$(if ${TQEM_SBOM_MANUFACTURER},--manufacturer '${TQEM_SBOM_MANUFACTURER}') \
		$(if ${TQEM_SBOM_MANUFACTURER_URL},--manufacturer-url '${TQEM_SBOM_MANUFACTURER_URL}')

.PHONY: sbom

# Checks every bundle SBOM against the vulnerability database and writes one report per bundle.
# Run it after the sbom target.

# A report against a stale database is worse than none, so an older database fails the run
export GRYPE_DB_MAX_ALLOWED_BUILT_AGE ?= 120h

cve-report:
	bundle-cve-report.sh '${TQEM_SBOM_OUTPUT_PATH}'

.PHONY: cve-report
