SHOGGOTH_SETUP_SCRIPT?=${CCWS_CACHE}/shoggoth/setup-client.sh
SHOGGOTH_SETUP_ENV_MK?=${CCWS_DIR}/make/shoggoth_env.mk

shoggoth_setup:
	@set -e; \
	if [ -z "$(SHOGGOTH_DOMAIN)" ]; then \
		echo "Warning: SHOGGOTH_DOMAIN is empty; skipping shoggoth setup." >&2; \
	else \
		mkdir -p "$$(dirname "$(SHOGGOTH_SETUP_SCRIPT)")"; \
		curl -fsSL "http://$(SHOGGOTH_DOMAIN)/setup-client.sh" -o "$(SHOGGOTH_SETUP_SCRIPT)"; \
		sh "$(SHOGGOTH_SETUP_SCRIPT)" \
			--client-conf "$(SHOGGOTH_CFG_DIR)" \
			--apt-cache \
			--domain "$(SHOGGOTH_DOMAIN)"; \
		sed -n '/^[A-Za-z_][A-Za-z0-9_]*=/s/^/export /p' \
			"$(SHOGGOTH_CFG_DIR)/env" > "$(SHOGGOTH_SETUP_ENV_MK).tmp"; \
		mv "$(SHOGGOTH_SETUP_ENV_MK).tmp" "$(SHOGGOTH_SETUP_ENV_MK)"; \
	fi
