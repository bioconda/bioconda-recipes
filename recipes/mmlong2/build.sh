#!/usr/bin/env bash

mkdir -p $PREFIX/bin/ $PREFIX/lib/mmlong2
cp -r src $PREFIX/lib/mmlong2
ln -s ../lib/mmlong2/src/mmlong2.sh $PREFIX/bin/mmlong2
ln -s ../lib/mmlong2/src/mmlong2-db.sh $PREFIX/bin/mmlong2-db
chmod +x $PREFIX/bin/mmlong2 $PREFIX/bin/mmlong2-db
