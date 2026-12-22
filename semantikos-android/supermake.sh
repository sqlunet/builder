#!/bin/bash
# 06/09/2023
#./_mymake.sh xn --plus make initial
#./_mymake.sh xn --plus make params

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

# target
case "$1" in
	'xn'|'wn'|'oewn'|'vn'|'sn'|'fn'|'all')
		target="$1"
		[ "$#" -eq 0 ] || shift
		;;
esac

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

echo "target: $target"
echo "dataset: $dataset"
echo "from: $from"

# M A I N

echo -e "${Y}S E M A N T I K O S${Z}"

case "$from" in

        initial) echo -e "${bY}${K}initial${Z}"
              confirm_or_exit "Start make"
              ;&
                
        prepare) echo -e "${bY}${K}prepare${Z}"
              ./prepare.sh "$dataset"
              ;&
                
	      make) echo -e "${bY}${K}make${Z}"
	            if [ "${target}" == "all" ]; then
	              for t in xn wn oewn vn sn fn; do
	                ./make.sh "${t}" "${dataset}" "${TAG}" "${BUILD}" $1
	              done
	            else
	              ./make.sh "${target}" "${dataset}" "${TAG}" "${BUILD}" $1
	            fi
		          ;;

        upload) echo -e "${bY}${K}upload${Z}"
              confirm_or_exit "Upload"
		          ./_upload.sh
              ;&

        end) echo -e "${bY}${K}end${Z}"
              ;;

        *) echo -e "${R}Illegal op '$from'${Z}"
              ;;
esac

