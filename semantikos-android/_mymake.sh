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

# S O U R C E

source define_colors.sh
source define_confirm.sh
source define_build.sh

# A R G S

# dataset
case "$1" in
	'--plus'|'--base'|'--31')
		dataset="$1"
		[ "$#" -eq 0 ] || shift
		;;
esac

# op
from=$1
[ "$#" -eq 0 ] || shift
if [ -z "${from}" ]; then
  from=initial
fi

# M A I N

echo -e "${Y}S E M A N T I K O S${Z}"

case "$from" in

        initial) echo -e "${bY}${K}initial${Z}"
              confirm_or_exit "Start"
              ;&
                
        prepare) echo -e "${bY}${K}prepare${Z}"
              confirm_or_exit "Prepare"
		          ./_prepare.sh "$dataset"
              ;;
                
	      makexn) echo -e "${BG_B}${W} XN ${tag} ${version} ${Z}"
		          ./make-xn.sh "${dataset}" "${TAG}" "${BUILD}"
		          ;;

	      makeall) echo -e "${bY}${K}make${Z}"
              ./make-all.sh
              ;&
                
        upload) echo -e "${bY}${K}upload${Z}"
              confirm_or_exit "Upload"
		          ./_upload.sh
              ;&

        end) echo -e "${bY}${K}end${Z}"
                ;;
esac

