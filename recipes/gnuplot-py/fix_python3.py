"""Fix Python 2 APIs whose syntax is accepted unchanged by lib2to3."""

from pathlib import Path


persist_setup = (
    "        if persist:\n            if not test_persist():",
    "        self.gnuplot = None\n        if persist:\n            if not test_persist():",
)
persist_error = (
    "raise '-persist does not seem to be supported '",
    "raise RuntimeError('-persist is not supported by this version of gnuplot')",
)

replacements = {
    "setup.py": [("from __init__ import __version__", "__version__ = '1.8'")],
    "_Gnuplot.py": [
        (" is bytes", " is str"),
        ("string.join(plotcmds, ', ')", "', '.join(plotcmds)"),
        ("string.join(cmd)", "' '.join(cmd)"),
        ("string.join(list(keyw.keys()), ', ')", "', '.join(keyw)"),
        ("string.join(setterm)", "' '.join(setterm)"),
    ],
    "PlotItems.py": [
        (" is bytes", " is str"),
        (" is not bytes", " is not str"),
        ("[bytes, int]", "[str, int]"),
        ("string.join(cmd)", "' '.join(cmd)"),
        ("string.join([", "' '.join(["),
        (
            "string.join(subopts, ':'),",
            "':'.join(subopts),",
        ),
    ],
    "funcutils.py": [("import Gnuplot, utils", "import Gnuplot\nfrom . import utils")],
    "gp.py": [("string.replace(s, c,", "s.replace(c,")],
    "gp_java.py": [persist_setup, persist_error],
    "gp_macosx.py": [persist_setup, persist_error, ("string.find(response[0],", "response[0].find(")],
    "gp_unix.py": [persist_setup, persist_error, ("string.find(response[0],", "response[0].find(")],
    "termdefs.py": [(" is not bytes", " is not str")],
    "utils.py": [
        ("numpy.float_", "numpy.float64"),
        ("string.join(['%s'] * columns, item_sep)", "item_sep.join(['%s'] * columns)"),
    ],
}

for filename, substitutions in replacements.items():
    path = Path(filename)
    contents = path.read_text(encoding="utf-8")
    for original, replacement in substitutions:
        if original not in contents:
            raise ValueError(f"Expected Python 2 code {original!r} in {filename}")
        contents = contents.replace(original, replacement)
    path.write_text(contents, encoding="utf-8")
