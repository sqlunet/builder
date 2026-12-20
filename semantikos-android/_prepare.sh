#!/bin/bash
# 13/10/2024

set -Eeo pipefail
on_err() {
  local exit_code=$?
  local line_no=${BASH_LINENO[0]}
  local source_file=${BASH_SOURCE[1]}
  echo "Error in ${source_file}, line ${line_no} (exit code: ${exit_code})."
}
trap on_err ERR

# A R G S
# plus, base, 31
dataset="$1"
dataset="${dataset:2}"
if [ -z "$dataset" ]; then
	dataset='plus'
fi

# S O U R C E S

source define_colors.sh
source define_build.sh

# F U N C T I O N S

function check()
{
	local f="$1"
	if [ ! -e "${f}" ]; then
		echo -e "${R}${f}${Z} does not exist"
		return 1
	fi
	echo -e "${G}${f}${Z}"
}

function gen_indexes() {
  local unzipped_dir="$1"
  echo -e "${M}gen indexes in ${unzipped_dir}${Z}"
  awk 'match($0, /`[^`]*`/) { print substr($0, RSTART, RLENGTH) }' "${unzipped_dir}"/sql/sqlite/index/*.sql
}

function remove_indexes() {
  local unzipped_dir="$1"
  echo -e "${M}removing indexes in ${unzipped_dir}${Z}"
  rm -f "${unzipped_dir}"/sql/sqlite/index/*.sql
}

function tweak_script() {
  local unzipped_dir="$1"
  echo -e "${M}tweaking restore script in ${unzipped_dir}${Z}"
  sed -i -r 's/sqlite3 (.*)$/sqlite3 -bail \1 2>>LOG || echo -e "${R}FAILED ${sqlfile}${Z}"/g' "${unzipped_dir}"/restore-sqlite.sh
}

# D I R S

from_wn=/mnt/data/dev/oewn/dist/data/sql/

from=..
from=$(readlink -m ${from})

dir="data/${dataset}"
mkdir -p "${dir}"
dir=$(readlink -m ${dir})

case "$dataset" in
	'plus'|'base') 
		wn=oewn-${dataset}-${TAG}-sqlite-${BUILD}
		tag="oewn${TAG}-${dataset}"
		;;
  	'31')   
  		wn=wn-${dataset}-sqlite-${BUILD}
  		tag=wn${TAG31}
  		;;
esac

# M A I N

declare -A BY_KEY_ZIPS
export BY_KEY_ZIPS=(
[wn]="${from_wn}/${wn}.zip"
[bnc]="${from}/bnc/sql-${dataset}/bnc-data_resolved-${tag}-sqlite-${BUILD}.zip"
[fn]="${from}/fn/sql-${dataset}/fn-data_resolved-${tag}-sqlite-${BUILD}.zip"
[pb]="${from}/pb/sql-${dataset}/pb-data_resolved-${tag}-sqlite-${BUILD}.zip"
[pm]="${from}/pm/sql-${dataset}/pm-data_resolved-${tag}-sqlite-${BUILD}.zip"
[sl]="${from}/sl/sql-${dataset}/sl-data_resolved-${tag}-sqlite-${BUILD}.zip"
[sn]="${from}/sn/sql-${dataset}/sn-data_resolved-${tag}-sqlite-${BUILD}.zip"
[su]="${from}/su/sql-${dataset}/su-data_resolved-${tag}-sqlite-${BUILD}.zip"
[vn]="${from}/vn/sql-${dataset}/vn-data_resolved-${tag}-sqlite-${BUILD}.zip"
)
export KEYS_ZIPS="${!BY_KEY_ZIPS[*]}"

rm -fR "${dir:?}"/*
for k in ${KEYS_ZIPS}; do
  z=${BY_KEY_ZIPS[$k]}
  if check "${z}"; then
    pushd "${dir}" > /dev/null || exit
      ln -s "${z}" "./${k}.zip"
      unzip -q "${z}" -d "${k}"
      gen_indexes "${dir}/${k}"
      tweak_script "${dir}/${k}"
    popd > /dev/null || exit
  else
    exit 1
  fi
done
