#!/bin/bash
# 05/09/2023

set -e

source define_build.sh

tag="${TAG}"
version="${BUILD}"

source define_colors.sh

./_prepare.sh
echo -e "${BG_B}${W} OEWN ${tag} ${version} ${Z}"
./make-oewn.sh "${tag}" "${version}"

