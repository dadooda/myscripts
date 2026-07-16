#!/usr/bin/env bash

#
# Print parts of my typical (highly opinionated) `.gitignore`.
#

cat <<EOT

# Old etc.
*.old*
*.orig
/*.patch
*.ref*

# Variable data.
/var/

# Intermediate vendor solutions.
/vendor/

# VS Code.
/*.code-workspace
/.kilo/*
/.vscode/*
!/.vscode/*.json

EOT
