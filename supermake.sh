#!/bin/bash

set -Eeo pipefail
on_err() {
  local exit_code=$?
  local line_no=${BASH_LINENO[0]}
  local source_file=${BASH_SOURCE[1]}
  echo "Error in ${source_file}, line ${line_no} (exit code: ${exit_code})."
}
trap on_err ERR

# ./supermake.sh --31
# ./supermake.sh --31
# ./superymake.sh --31
# ./supermake.sh --31 build
# ./supermake.sh --31 build
# ./supermake.sh --31 build

# S O U R C E

source define_colors.sh
source define_confirm.sh
source define_age.sh

# A R G S

# dataset
dataset='--plus'
if [ "$1" == "--plus" ]; then
  dataset="--plus"
  [ "$#" -eq 0 ] || shift
fi
if [ "$1" == "--base" ]; then
  dataset="--base"
  [ "$#" -eq 0 ] || shift
fi
if [ "$1" == "--31" ]; then
  dataset="--31"
  [ "$#" -eq 0 ] || shift
fi

from=$1
[ "$#" -eq 0 ] || shift
if [ -z "${from}" ]; then
  from=initial
fi

# M A I N

echo -e "${Y}S Q L U N E T${Z}"

case "$from" in
        age|age_base) echo -e "${bY}${K}age base${Z}"
                pushd nids/oewn-base > /dev/null
                for f in *.ser *.json; do
                    age "${f}"
                done
                popd  > /dev/null
                ;&

        age_plus) echo -e "${bY}${K}age plus${Z}"
                pushd nids/oewn-plus > /dev/null
                for f in *.ser *.json; do
                    age "${f}"
                done
                popd  > /dev/null
                ;&

        age_w31) echo -e "${bY}${K}age 31${Z}"
                pushd nids/wn31 > /dev/null
                for f in *.ser *.json; do
                    age "${f}"
                done
                popd  > /dev/null
                ;&

        initial) echo -e "${bY}${K}initial${Z}"
                confirm_or_exit "Start"
                ;&
                
        legacy) echo -e "${bY}${K}legacy${Z}"
                echo -e "${Y}L E G A C Y${Z}"
                ./generate-legacy.sh all
                ;&
                
        export) echo -e "${bY}${K}export${Z}"
                echo -e "${Y}E X P O R T ${Z}"
                ./build.sh ${dataset} "vn pb fn" "-export"
                ;&

        build) echo -e "${bY}${K}build${Z}"
                echo -e "${Y}B U I L D${Z}"
                ./build.sh ${dataset} all
                ;&

        postbuild|schema) echo -e "${bY}${K}schema${Z}"
                echo -e "${Y}S C H E M A${Z}"
                ./generate-schema.sh ${dataset} all
                ;&

        pack) echo -e "${bY}${K}pack${Z}"
                echo -e "${Y}P A C K${Z}"
                ./pack.sh ${dataset}
                ;&

        end) echo -e "${bY}${K}end${Z}"
                ;;

        *) echo -e "${R}Illegal op '$from'${Z}"
              ;;
esac

