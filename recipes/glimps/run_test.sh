#!/bin/bash
# Tool-free subset of the suite (pure + mocked tests; the
# end-to-end tests need the external tools and run in the
# project's own CI). This runs in conda-build's test phase,
# where test.requires (pytest) and source_files (tests/) are
# present. It must not move into meta.yaml test.commands: the
# mulled-build container contains only the package and its
# runtime dependencies, so pytest and tests/ are absent there.
set -e
python -m pytest tests/test_pure_functions.py tests/test_modern_engine.py tests/test_pipeline_error.py -q
