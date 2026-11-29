CCWS_AI?=qwen
CCWS_AI_SRC_OUTER?=${CCWS_SOURCE_DIR}
CCWS_AI_SRC_INNER?=/ccws/workspace/src

CCWS_AI_CONTAINER?=asherikov/ccws:${CCWS_DOCKER_DISTRO}

SHOGGOTH_CFG_DIR?=${HOME}/.config/shoggoth

ai_common_setup: ssh_keygen_if_none
	mkdir -p "${CCWS_BUILD_DIR_BASE}"
	mkdir -p "${CCWS_INSTALL_DIR_BASE}"
	mkdir -p "${CCWS_ARTIFACTS_DIR_BASE}"
	# shared apt cache
	mkdir -p "${CCWS_CACHE}/${CCWS_DOCKER_DISTRO}/apt/cache"
	mkdir -p "${CCWS_CACHE}/${CCWS_DOCKER_DISTRO}/apt/lists"
	#
	mkdir -p "${CCWS_AI_SRC_OUTER}/.ccws/${CCWS_AI}"
	mkdir -p "${CCWS_ARTIFACTS_DIR_BASE}/${CCWS_AI}/log"

qwen:
	test -z "${DIR}" || ${MAKE} qwen_ccws CCWS_AI_SRC_OUTER=${DIR} CCWS_AI_SRC_INNER=${CCWS_AI_SRC_INNER}/`basename ${DIR}`
	test -n "${DIR}" || ${MAKE} qwen_ccws

shoggoth:
	${MAKE} ${CCWS_AI} CCWS_AI_CONTAINER=slave.s.local/slave:${CCWS_DOCKER_DISTRO}

qwen_ccws:
	${MAKE} ai_common_setup CCWS_AI=qwen
	#--user `id -u`:`id -g` # interferes with sudo
	#--ipc host # no constraints on shared memory
	# no-aaaa # disable ipv6, not accessible from ipv4 networks
	eval `ssh-agent` \
		&& ssh-add "${CCWS_SSH_KEY}" \
		&& docker run --rm -ti \
			--ipc host \
			--net host \
			--security-opt seccomp:unconfined \
			--dns-opt='no-aaaa' \
			`test ! -d "${SHOGGOTH_CFG_DIR}" || echo "--env-file=${SHOGGOTH_CFG_DIR}/env"` \
			-e "CCWS_CACHE=/cache" \
			-e "DISPLAY=${DISPLAY}" \
			-e "SSH_AUTH_SOCK=$${SSH_AUTH_SOCK}" \
			`test ! -d "${SHOGGOTH_CFG_DIR}" \
				|| (echo "--volume=${SHOGGOTH_CFG_DIR}/apt-cache.conf:/etc/apt/apt.conf.d/00-shoggoth-apt-cache" \
					&& echo "--volume=${SHOGGOTH_CFG_DIR}/tea-config.yml:/home/ccws/.config/tea/config.yml")` \
			-v /tmp/.X11-unix:/tmp/.X11-unix \
			-v /dev/dri:/dev/dri \
			-v "$${SSH_AUTH_SOCK}:$${SSH_AUTH_SOCK}" \
			-v "${CCWS_CACHE}:/cache" \
			-v "${CCWS_CACHE}/${CCWS_DOCKER_DISTRO}/apt/cache:/var/cache/apt" \
			-v "${CCWS_CACHE}/${CCWS_DOCKER_DISTRO}/apt/lists:/var/lib/apt/lists/" \
			-v "${CCWS_DIR}/profiles/build/qwencode/user:/ccws/ccws/profiles/build/qwencode/user" \
			-v "${CCWS_DIR}/profiles/build/qwencode/global:/ccws/ccws/profiles/build/qwencode/global" \
			-v "${CCWS_ROOT}/ccws/profiles/build/qwencode/user/skills:/ccws/ccws/profiles/build/qwencode/user/skills/" \
			-v "${CCWS_ROOT}/agentic_coding_plugin/skills/ccws:/ccws/ccws/profiles/build/qwencode/user/skills/ccws" \
			-v "${CCWS_DIR}/examples/skel/tmux.conf:/home/ccws/.tmux.conf" \
			-v "${CCWS_DIR}/examples/skel/.config/nvim/init.vim:/home/ccws/.config/nvim/init.vim" \
			-v "${CCWS_DIR}/examples/skel/.config/nvim/init.vim:/root/.config/nvim/init.vim" \
			-v ".gitignore:/ccws/.qwenignore:ro" \
			-v "${CCWS_AI_SRC_OUTER}:${CCWS_AI_SRC_INNER}" \
			-v "${CCWS_AI_SRC_OUTER}/.ccws/qwen:/ccws/.qwen/" \
			-v "${CCWS_INSTALL_DIR_BASE}:/ccws/workspace/install" \
			-v "${CCWS_ARTIFACTS_DIR_BASE}:/ccws/workspace/artifacts" \
			${CCWS_AI_CONTAINER} \
		; kill $${SSH_AGENT_PID}
	# -v "${CCWS_SYSROOT_DIR_BASE}:/ccws/workspace/sysroot"
