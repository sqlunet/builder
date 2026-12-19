#!/bin/bash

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
source define_age.sh

# A R G S

from=$1
[ "$#" -eq 0 ] || shift
if [ -z "${from}" ]; then
  from=initial
fi

# M A I N
dataset=''
echo -e "${Y}O E W N${Z}"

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
                
        schema) echo -e "${bY}${K}schema${Z}"
                echo -e "${Y}S C H E M A${Z}"
                ./generate-schema.sh all
                ;&
                
        export) echo -e "${bY}${K}export${Z}"
                echo -e "${Y}E X P O R T ${Z}"
                ./build.sh ${dataset} "vn pb fn" "-export"
                ;&

        build) echo -e "${bY}${K}build${Z}"
                echo -e "${Y}B U I L D${Z}"
                ./build.sh all
                ;&
                ./build.sh ${dataset} all

        pack) echo -e "${bY}${K}pack${Z}"
                echo -e "${Y}P A C K${Z}"
                ./pack.sh ${dataset}
                ./pack31.sh ${dataset}
                ;&

        end) echo -e "${bY}${K}end${Z}"
                ;;
esac

