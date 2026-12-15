shoggoth_setup:
	@test -z "$(SHOGGOTH_DOMAIN)" \
		|| printf '%s\n' \
			'Acquire::http::Proxy "http://apt-cache.$(SHOGGOTH_DOMAIN)";' \
			'Acquire::https::Proxy "false";' \
			| sudo tee "/etc/apt/apt.conf.d/00-shoggoth-apt-cache" > /dev/null
