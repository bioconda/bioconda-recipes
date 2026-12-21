#!/bin/bash

cat <<'EOF' >> "${PREFIX}/.messages.txt"

eggNOG-mapper: the eggNOG databases (about 45 GB) are not included in this
package. Download them once into a directory of your choice:

    mkdir -p /path/to/eggnog_data
    download_eggnog_data.py --data_dir /path/to/eggnog_data

and point emapper.py to it with '--data_dir /path/to/eggnog_data'
(or 'export EGGNOG_DATA_DIR=/path/to/eggnog_data' for both commands).

download_eggnog_data.py options: -y (no prompts), -M (MMseqs2 database),
-P (Pfam database); see 'download_eggnog_data.py --help'.

EOF
