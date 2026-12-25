#!/bin/bash

# -std=gnu17: the 2.3.4 sources predate C23 (empty parameter lists in
# prototypes), which recent compilers use by default.
make CC="${CC} -std=gnu17 -fcommon ${CFLAGS} ${CPPFLAGS} ${LDFLAGS}"

install -d "${PREFIX}/bin"
install structure "${PREFIX}/bin/"
