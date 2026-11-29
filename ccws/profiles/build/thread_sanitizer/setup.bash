#!/bin/bash -x

# fail on error
set -e
set -o pipefail

##########################################################################################
CCWS_PRIMARY_BUILD_PROFILE=${CCWS_PRIMARY_BUILD_PROFILE:-"$(basename "$(dirname "${BASH_SOURCE[0]}")")"}
source "$(dirname "${BASH_SOURCE[0]}")/../${1:-"common"}/setup.bash" "${@:2}" ""

##########################################################################################

# thread
# not supported on Linux (yet?): ignore_noninstrumented_modules=1:ignore_interceptors_accesses=1
TSAN_OPTIONS=second_deadlock_stack=1:suppressions=${BUILD_PROFILES_DIR}/thread_sanitizer/thread.supp:history_size=7:halt_on_error=1
export TSAN_OPTIONS

# ThreadSanitizer maps shadow/meta/heap memory at fixed addresses and aborts on
# unexpected mappings at startup, see CheckAndProtect() in
# libsanitizer/tsan/tsan_platform_posix.cpp. PIE binaries are loaded at
# ELF_ET_DYN_BASE + arch_mmap_rnd(), and with vm.mmap_rnd_bits >= 29 (GitHub
# runners use 32) land above kMidAppMemEnd, hence disable address space
# randomization when running tests. Disabling randomization requires the
# personality syscall, which container runtimes block via their default seccomp
# profile -- only apply the wrapper if it actually works.
if setarch "$(uname -m)" -R true 2>/dev/null; then
    CCWS_TEST_WRAPPER="setarch $(uname -m) -R"
    export CCWS_TEST_WRAPPER
fi

