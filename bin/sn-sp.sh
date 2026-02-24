#!/usr/bin/env bash

#
# Print Bash code.
#

cat <<EOT
# Get script name & path.
SN=\${0##*/}
SP=\${0%/*}
# WARNING! When including as \`. file.sh\`, these both will be "file.sh"!
#SN=\${BASH_SOURCE[0]##*/}
#SP=\${BASH_SOURCE[0]%/*}'
EOT
