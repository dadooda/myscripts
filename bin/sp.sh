#!/usr/bin/env bash

#
# Print Bash code.
#

cat <<EOT
# Get script path.
SP=\${0%/*}
# WARNING! When including as \`. file.sh\`, this will be "file.sh"!
#SP=\${BASH_SOURCE[0]%/*}
EOT
