#!/bin/bash
# Installs the jars and launchers of the tools package; the commands get the prefix splitstree6-,
# since names such as webserver and sample-trees could belong to anybody.
set -euxo pipefail

share="$PREFIX/share/splitstree6"
mkdir -p "$share" "$PREFIX/bin"
src=$(dirname "$(find . -type d -name tools | head -1)")     # the zip has one top directory, which is stripped
cp -R "$src/lib" "$src/tools" "$share/"

rm -f "$share"/lib/jars/github-updater-*.jar                 # conda does the updates (and it is not open source)

# lib/splitstree-env of the release refuses an x86_64 Java on an Apple silicon Mac, also in the
# x86_64 tools; started as x86_64, it sees an x86_64 machine and the tools run under Rosetta
start=""
[ "${target_platform:-}" != osx-64 ] || start="arch -x86_64 "

for launcher in "$share"/tools/*; do
	tool=$(basename "$launcher")
	# the version, for the methods text; the second option stops warnings of Java 24 and later
	sed -i.bak "s|^    -Dfile.encoding=UTF8|    -Dapp.version=$PKG_VERSION\n    --enable-native-access=javafx.graphics,ALL-UNNAMED\n&|" "$launcher"
	rm "$launcher.bak"
	grep -q "app.version=$PKG_VERSION" "$launcher"
	chmod +x "$launcher"
	command="splitstree6-$tool"
	[ "$tool" != splitstree6 ] || command=splitstree6
	cat > "$PREFIX/bin/$command" <<END
#!/bin/bash
export JAVA_HOME="$PREFIX/lib/jvm"
exec ${start}"$share/tools/$tool" "\$@"
END
	chmod +x "$PREFIX/bin/$command"
done
