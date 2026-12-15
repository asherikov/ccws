THIS_MAKEFILE=ccws/tests/test_main_ros2_ccws2.mk
TEST_SOURCE_DIR?=src

export ROS_DISTRO?=foxy


test:
	# ---
	${MAKE} -f ${THIS_MAKEFILE} test_shoggoth
	# ---
	# package & profile creation
	${MAKE} wspurge
	rm -Rf ccws/profiles/build/test_profile/
	${MAKE} bp_new BUILD_PROFILE=test_profile,reldebug
	${MAKE} bp_install_build BUILD_PROFILE=test_profile
	${MAKE} wsinit
	${MAKE} new PKG=test_pkg EMAIL=example@example.org AUTHOR=example
	${MAKE} wsscrape_all
	${MAKE} dep_to_repolist PKG=test_pkg
	${MAKE} -f ccws/tests/fragments/wsupdate.mk
	${MAKE} log_output TARGET=wsstatus
	${MAKE} dep_install PKG=test_pkg
	${MAKE} test_pkg BUILD_PROFILE=test_profile
	# ---
	${MAKE} -f ${THIS_MAKEFILE} test_dependencies
	${MAKE} -f ${THIS_MAKEFILE} test_deb
	${MAKE} -f ${THIS_MAKEFILE} test_cmake_toolchain
	# ---
	# test various build profiles
	sudo apt install ros-${ROS_DISTRO}-ros2cli # used to test setup.bash
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=addr_undef_sanitizers EXEC_PROFILE=address_sanitizer
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=thread_sanitizer EXEC_PROFILE=thread_sanitizer
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=clang
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=clang_tidy CCWS_BUILD_CACHE_TOOL=buildcache
	${MAKE} buildcache_stats
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=clang_tidy
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=scan_build
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=deprecate,coverage,reldebug
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=build_profiler
	${MAKE} -f ${THIS_MAKEFILE} build_with_profile BUILD_PROFILE=reldebug
	bash -c "source setup.bash && ros2"
	# ---
	# clangd + iwyu (both use reldebug compilation database)
	${MAKE} bp_install_build BUILD_PROFILE=clangd,reldebug
	${MAKE} BUILD_PROFILE=clangd,reldebug
	${MAKE} BUILD_PROFILE=iwyu,static_checks,reldebug || true
	# ---
	# codebase_memory_mcp
	${MAKE} bp_install_build BUILD_PROFILE=codebase_memory_mcp
	${MAKE} BUILD_PROFILE=codebase_memory_mcp
	${MAKE} bp_codebase_memory_mcp_kill
	# ---
	# check valgrind exec profile
	${MAKE} ep_install EXEC_PROFILE=valgrind
	${MAKE} wstest EXEC_PROFILE=valgrind
	# ---
	# check core_pattern exec profile
	${MAKE} ep_install EXEC_PROFILE=core_pattern
	${MAKE} wstest EXEC_PROFILE="core_pattern valgrind"
	# ---
	# documentation
	${MAKE} bp_install_build BUILD_PROFILE=doxygen
	${MAKE} PKG=examples_rclcpp_minimal_subscriber BUILD_PROFILE=doxygen
	${MAKE} BUILD_PROFILE=doxygen
	${MAKE} graph PKG=examples_rclcpp_minimal_subscriber
	${MAKE} graph
	${MAKE} graph_reverse PKG=examples_rclcpp_minimal_subscriber
	${MAKE} cache_clean
	# ---
	# clang_format
	${MAKE} bp_install_build BUILD_PROFILE=clang_format
	${MAKE} BUILD_PROFILE=clang_format
	# ---
	${MAKE} wspurge
	${MAKE} wsinit
	${MAKE} add REPO="https://github.com/asherikov/ariles.git" VERSION="head_2"
	${MAKE} set_repo_version REPO="https://github.com/asherikov/ariles.git" VERSION="head_2"
	${MAKE} rm REPO="https://github.com/asherikov/ariles.git"
	${MAKE} add REPO="https://github.com/asherikov/ariles.git" VERSION="head_2"
	${MAKE} wsupdate_shallow
	${MAKE} dep_install CCWS_DEP_TYPE=build
	${MAKE} dep_install
	${MAKE} ros2param
	# ---
	# cppcheck
	cp -R ccws/examples/.ccws "${TEST_SOURCE_DIR}"
	${MAKE} bp_install_build BUILD_PROFILE=cppcheck
	${MAKE} BUILD_PROFILE=cppcheck,reldebug
	rm -Rf "${TEST_SOURCE_DIR}/.ccws"
	# ---
	# static checks
	-sudo apt purge flake8 # broken?
	-sudo python3 -m pip flake8
	-find /usr/lib/python3/ -iname "*flake8*" | xargs sudo rm -Rf
	${MAKE} bp_install_build BUILD_PROFILE=static_checks
	${MAKE} BUILD_PROFILE=static_checks

test_shoggoth:
	${MAKE} shoggoth_setup
	test ! -f /etc/apt/apt.conf.d/00-shoggoth-apt-cache
	${MAKE} shoggoth_setup SHOGGOTH_DOMAIN=s.local
	test -f /etc/apt/apt.conf.d/00-shoggoth-apt-cache
	sudo rm -f /etc/apt/apt.conf.d/00-shoggoth-apt-cache

test_dependencies:
	${MAKE} bp_purge
	${MAKE} wspurge
	${MAKE} new PKG=test_dependencies
	cp -R ccws/tests/dependencies/package.xml "${TEST_SOURCE_DIR}/test_dependencies"
	${MAKE} dep_install PKG=test_dependencies
	${MAKE} wspurge
	${MAKE} add REPO="https://github.com/ros2/examples" VERSION="${ROS_DISTRO}"
	${MAKE} wsupdate_shallow
	${MAKE} dep_to_repolist
	${MAKE} dep_install
	${MAKE} wsupdate_shallow
	# ---
	# drop downloaded ROS packages, we are going to install binaries
	${MAKE} wsclean
	mv "${TEST_SOURCE_DIR}/examples" ./
	rm -Rf "${TEST_SOURCE_DIR}"/*
	mv examples "${TEST_SOURCE_DIR}"
	${MAKE} dep_install PKG=examples_rclcpp_minimal_subscriber

test_deb:
	${MAKE} bp_install_build BUILD_PROFILE=deb
	${MAKE} examples_rclcpp_minimal_subscriber BUILD_PROFILE=deb,reldebug
	${MAKE} deb_lint PKG=examples_rclcpp_minimal_subscriber BUILD_PROFILE=deb,reldebug
	sudo dpkg -i artifacts/*/*.deb
	dpkg --get-selections | grep minimal-subscriber | cut -f 1 |  xargs sudo apt purge --yes
	${MAKE} examples_rclcpp_minimal_subscriber BUILD_PROFILE=deb,reldebug CCWS_DEB_SUBPACKAGES=ON
	${MAKE} deb_lint PKG=examples_rclcpp_minimal_subscriber BUILD_PROFILE=deb,reldebug CCWS_DEB_SUBPACKAGES=ON
	ls artifacts/*/*-dev.deb artifacts/*/*-dbg.deb
	${MAKE} examples_rclcpp_minimal_subscriber BUILD_PROFILE=deb,notests,reldebug

test_cmake_toolchain:
	# workspace cmake toolchain
	${MAKE} wsclean
	cp -R ccws/examples/.ccws "${TEST_SOURCE_DIR}/"
	echo 'message(FATAL_ERROR "toolchain inclusion")' > "${TEST_SOURCE_DIR}/.ccws/toolchain.cmake"
	# should fail
	! ${MAKE} examples_rclcpp_minimal_subscriber
	rm -Rf "${TEST_SOURCE_DIR}/.ccws"

build_with_profile:
	${MAKE} wsclean
	${MAKE} bp_install_build
	${MAKE} build_all
	${MAKE} examples_rclcpp_minimal_subscriber
	# workspace test
	${MAKE} wstest
	${MAKE} wsctest
	# test recursively
	${MAKE} test_with_deps PKG=examples_rclcpp_minimal_subscriber
	${MAKE} ctest_with_deps PKG=examples_rclcpp_minimal_subscriber
	${MAKE} test_results
	# test exceptions
	cp -R ccws/examples/.ccws "${TEST_SOURCE_DIR}/"
	${MAKE} test_with_deps PKG=examples_rclcpp_minimal_subscriber
	${MAKE} ctest_with_deps PKG=examples_rclcpp_minimal_subscriber
	rm -Rf "${TEST_SOURCE_DIR}/.ccws"
