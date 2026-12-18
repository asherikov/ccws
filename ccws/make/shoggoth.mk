shoggoth_setup:
	test -z "$(SHOGGOTH_DOMAIN)" || ${MAKE} private_shoggoth_setup
	test -n "$(SHOGGOTH_DOMAIN)" || echo "Warning: SHOGGOTH_DOMAIN is empty; skipping shoggoth setup." >&2

private_shoggoth_setup:
	${MAKE} download \
		CCWS_CACHE="$(CCWS_BUILD_DIR)" \
		CCWS_DOWNLOAD_DIR=shoggoth \
		FILES="http://$(SHOGGOTH_DOMAIN)/setup-client.sh"
	sh "$(CCWS_BUILD_DIR)/shoggoth/setup-client.sh" \
		--client-conf "$(CCWS_BUILD_DIR)/shoggoth" \
		--apt-cache \
		--domain "$(SHOGGOTH_DOMAIN)"
	sed -n '/^[A-Za-z_][A-Za-z0-9_]*=/s/^/export /p' \
		"$(CCWS_BUILD_DIR)/shoggoth/env" > "$(CCWS_BUILD_DIR)/shoggoth/env.mk.tmp"
	mv "$(CCWS_BUILD_DIR)/shoggoth/env.mk.tmp" "$(CCWS_BUILD_DIR)/shoggoth/env.mk"
