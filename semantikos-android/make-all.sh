#!/bin/bash
# 06/09/2023

set -Eeo pipefail
on_err() {
  local exit_code=$?
  local line_no=${BASH_LINENO[0]}
  local source_file=${BASH_SOURCE[1]}
  echo "Error in ${source_file}, line ${line_no} (exit code: ${exit_code})."
}
trap on_err ERR

source define_build.sh

tag="${TAG}"
tag31="${TAG31}"
version="${BUILD}"

source define_colors.sh

echo -e "${BG_B}${W} OEWN ${tag} ${version} ${Z}"
./make-oewn.sh "${tag}" "${version}"

echo -e "${BG_B}${W} SN ${tag} ${version} ${Z}"
./make-sn.sh "${tag}" "${version}"

echo -e "${BG_B}${W} VN ${tag} ${version} ${Z}"
./make-vn.sh "${tag}" "${version}"

echo -e "${BG_B}${W} FN ${tag} ${version} ${Z}"
./make-fn.sh "${tag}" "${version}"

echo -e "${BG_B}${W} XN ${tag} ${version} ${Z}"
./make-xn.sh "${tag}" "${version}"

echo -e "${BG_B}${W} WN31 ${tag31} ${version} ${Z}"
./make-wn.sh "${tag31}" "${version}"

