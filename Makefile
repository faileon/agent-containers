.PHONY: all clean base base-legacy claude-code openai-codex open-code

# Determine container engine (podman or docker)
CONTAINER_ENGINE := $(shell which podman 2>/dev/null || which docker 2>/dev/null)

# UID/GID of the in-container 'node' user of the legacy base. Defaults to the
# builder's, so bind-mounted host dirs are writable. Override: make claude-code HOST_UID=1000
HOST_UID ?= $(shell id -u)
HOST_GID ?= $(shell id -g)

# Note: the apt tool lists live in base/Dockerfile and base/Dockerfile.legacy
# (LOCAL_TOOLS ARG). Add tools there, not here.

# Ensure we have a container engine
ifeq ($(CONTAINER_ENGINE),)
$(error No container engine (podman/docker) found in PATH)
endif

all: base claude-code openai-codex open-code

# User-agnostic base (runtime user created by base/entrypoint.sh).
base:
	@echo "Building base image"
	$(CONTAINER_ENGINE) build \
		--pull \
		-t agent-base \
		-f base/Dockerfile base

# Old Debian base with a baked-in 'node' user, used by claude-code / openai-codex.
base-legacy:
	@echo "Building legacy base image"
	$(CONTAINER_ENGINE) build \
		--build-arg HOST_UID=$(HOST_UID) \
		--build-arg HOST_GID=$(HOST_GID) \
		-t agent-base:legacy \
		-f base/Dockerfile.legacy base

claude-code: base-legacy
	@echo "Building claude-code"
	$(CONTAINER_ENGINE) build \
		--no-cache \
		-t claude-code \
		-f claude-code/Dockerfile claude-code

openai-codex: base-legacy
	@echo "Building openai-codex"
	$(CONTAINER_ENGINE) build \
		--no-cache \
		-t openai-codex \
		-f openai-codex/Dockerfile openai-codex

open-code: base
	@echo "Building open-code"
	$(CONTAINER_ENGINE) build \
		--no-cache \
		-t open-code \
		-f open-code/Dockerfile open-code

clean:
	@echo "Removing container images"
	@for image in open-code claude-code openai-codex agent-base agent-base:legacy; do \
		if $(CONTAINER_ENGINE) image inspect $$image > /dev/null 2>&1; then \
			echo "Removing $$image"; \
			$(CONTAINER_ENGINE) rmi -f $$image; \
		else \
			echo "Image $$image does not exist, skipping"; \
		fi; \
	done
