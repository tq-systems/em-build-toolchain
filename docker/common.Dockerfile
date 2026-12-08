#
# base image for common settings and tools
#

ARG BASE_REGISTRY
ARG BASE_DOCKER_TAG
FROM ${BASE_REGISTRY}/ubuntu:${BASE_DOCKER_TAG}

# copy ./docker/etc
COPY ./docker/etc/ /etc/

# install basic tools
RUN apt-get update && apt-get -y upgrade && apt-get install -y \
	autoconf \
	automake \
	bash-completion \
	bsdmainutils \
	build-essential \
	curl \
	fakeroot \
	gawk \
	git \
	jq \
	libtool \
	nano \
	python3 \
	python3-pip \
	python3-venv \
	python3-yaml \
	rsync \
	software-properties-common \
	squashfs-tools \
	sudo \
	wget \
	unzip

# Install a fixed node version
# To update beyond the package version shipped in current Ubuntu base,
# we have to add the nodesource repository (via the nodesource setup script)
# and get their nodejs package.
ARG NODE_RELEASE=24
ARG NODE_VERSION=24.22.2
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_RELEASE}.x | bash -
RUN apt-get install -y nodejs=${NODE_VERSION}-1nodesource1 && apt-mark hold nodejs

# prepare working directory
ARG DOCKER_USER
ENV DOCKER_USER=${DOCKER_USER}
RUN mkdir /workspace && chown -R ${DOCKER_USER}:${DOCKER_USER} /workspace
WORKDIR /workspace

# Install a fixed yarn version directly, without corepack
ARG YARN_VERSION=4.18.1
ENV YARN_ENABLE_TELEMETRY=0
RUN curl -fsSL https://repo.yarnpkg.com/${YARN_VERSION}/packages/yarnpkg-cli/bin/yarn.js \
	-o /usr/local/lib/yarn.cjs && \
	printf '#!/bin/sh\nexec node /usr/local/lib/yarn.cjs "$@"\n' \
	> /usr/local/bin/yarn && \
	chmod +x /usr/local/bin/yarn && \
	npm uninstall -g corepack

# Set locales
ENV LC_ALL=C.UTF-8
ENV LANG=C.UTF-8
ENV LANGUAGE=C.UTF-8

# Prepare golang environment for further images
ENV GOPATH=/workspace/go
ENV PATH=/usr/local/go/bin:$PATH:$GOPATH/bin
ENV GO111MODULE=on
# Pipe instead of comma: go falls back to direct on any proxy error, not only on a missing module.
ENV GOPROXY=https://proxy.golang.org|direct
ARG GOPRIVATE
ENV GOPRIVATE=${GOPRIVATE}

# Enable access to local binaries and venv
ENV PATH=/opt/venv/bin:/home/${DOCKER_USER}/.local/bin:$PATH

# We need to add 'tqemci' user for sudoers to enable it for the 'docker' user
RUN printf "tqemci ALL=(ALL) NOPASSWD:ALL\n" >> /etc/sudoers

RUN python3 -m venv /opt/venv \
	&& pip install python-gitlab==8.5.0 pyyaml==6.0.3

# The executables of the library land in the venv, with its python3 in their shebang. The SDK
# environment of the aarch64 image puts its own python3 first, that one lacks the dependencies.
ENV LIB_PYTHON_VERSION=1.1.0
RUN pip install "tqem @ git+https://github.com/tq-systems/em-lib-python@v${LIB_PYTHON_VERSION}"

# Enable to use the scripts in further images
COPY ./scripts/*.sh /usr/local/bin/

# Enable to use the local usr dir in further images
COPY ./docker/usr/local/ /usr/local/

# install the TQ-EM shell library
ENV LIB_SHELL_VERSION=2.1.1
RUN git clone https://github.com/tq-systems/em-lib-shell /tmp/libshell \
	&& git -C /tmp/libshell checkout v${LIB_SHELL_VERSION} \
	&& make -C /tmp/libshell install && rm -rf /tmp/libshell

# Vulnerability scanner for the bundle SBOM. It ships as a single binary, the tarball also
# holds the licence and the readme. The hash is the one from grype_<version>_checksums.txt of the
# release.
ENV GRYPE_VERSION=0.122.1
ARG GRYPE_SHA256=f1ba7e2917ee1395618de20a98da0aa7c0fb1788927797651047c50502a37538
RUN curl -fsSLo /tmp/grype.tar.gz https://github.com/anchore/grype/releases/download/v${GRYPE_VERSION}/grype_${GRYPE_VERSION}_linux_amd64.tar.gz \
	&& echo "${GRYPE_SHA256}  /tmp/grype.tar.gz" | sha256sum -c - \
	&& tar -xzf /tmp/grype.tar.gz -C /usr/local/bin grype \
	&& rm /tmp/grype.tar.gz

# Hand-installed tools carry no package metadata, so their versions are exposed as
# labels and can be read back from the built image
LABEL tqem.tool.node="${NODE_VERSION}" \
	tqem.tool.yarn="${YARN_VERSION}" \
	tqem.tool.lib-shell="${LIB_SHELL_VERSION}" \
	tqem.tool.lib-python="${LIB_PYTHON_VERSION}" \
	tqem.tool.grype="${GRYPE_VERSION}"

# Placed last so a changing BUILD_TAG does not invalidate the cache of the
# expensive layers above
ARG BUILD_TAG=latest
ENV PUBLIC_TOOLCHAIN_DOCKER_TAG=${BUILD_TAG}
