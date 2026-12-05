#!/usr/bin/env bash
set -eu

# Classic Mac OS AppleScript bindings are unused on the supported platforms
# and have a non-UTF-8 source encoding that aborts Python's converter.
rm gnuplot_Suites.py
modules=(__init__.py _Gnuplot.py Errors.py PlotItems.py demo.py funcutils.py
         gp.py gp_cygwin.py gp_java.py gp_mac.py gp_macosx.py gp_unix.py
         gp_win32.py termdefs.py test.py utils.py)
"$PYTHON" -m lib2to3 -w -n "${modules[@]}"
"$PYTHON" "$RECIPE_DIR/fix_python3.py"
"$PYTHON" -m compileall -q -f setup.py "${modules[@]}"
"$PYTHON" -m pip install . --no-build-isolation --no-deps --no-cache-dir --use-pep517
