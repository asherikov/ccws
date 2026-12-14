#!/bin/bash -x

##########################################################################################
# to be used together with `thread_sanitizer` build profile
# see thread_sanitizer/setup.bash for more information

# Preload libtsan so the runtime initializes before any instrumented shared
# library constructors run. Without this, a non-instrumented executable loading
# an instrumented .so crashes during TSan initialization:
#   FATAL: ThreadSanitizer CHECK failed ... "((get_tls)) != ((0))"
# https://stackoverflow.com/questions/48833176/get-location-of-libasan-from-gcc-clang
LD_PRELOAD=$(gcc -print-file-name=libtsan.so)
export LD_PRELOAD

##########################################################################################
