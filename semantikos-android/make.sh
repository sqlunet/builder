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

# S O U R C E S

source define_colors.sh
source define_confirm.sh

# P A R A M S

echo "from $*"

# xn,wn,oewn,vn,sn,fn
target="$1"
if [ -z "$target" ]; then
	echo "define target as 1st param [xn,wn,oewn,vn,sn,fn]"
	exit 1
fi

# plus, base, 31
dataset="$2"
dataset="${dataset:2}"
if [ -z "$dataset" ]; then
	echo "define dataset as 2nd param [--plus,--base,--31]"
	exit 2
fi

tag="$3"
if [ -z "${tag}" ]; then
	echo "define tag as 2nd param [2026,31]"
	exit 3
fi

version="$4"
if [ -z "${version}" ]; then
	echo "define version as 4th param []"
	exit 4
fi

from="$5"
if [ -z "${from}" ]; then
	from=initial
fi

echo "target: $target"
echo "dataset: $dataset"
echo "tag: $tag"
echo "version: $version"
echo "from: $from"
source define_distrib.sh "$target"

# D I R S

src_dir="data/${dataset}"

# F I L E S

dest_dir="dist/${dataset}/db${suffix}"
basedb="sqlunet${suffix}"
db="${basedb}.sqlite"
dest_db=$(readlink -m "${dest_dir}/${db}")
semantikos_db="${basedb}.db"
semantikos_db_zip="${semantikos_db}.zip"

dest_semantikos_db="${dest_dir}/${semantikos_db}"

modules="$module1 $other_modules"

# C O L L E C T   I N D I C E S

function collect_indexes() {
  local unzipped_dir="$1"
  for m in $modules; do
    awk 'match($0, /`[^`]*`/) { print substr($0, RSTART, RLENGTH) }' "${unzipped_dir}"/${m}/sql/sqlite/index/*.sql
    done
}

# R U N

echo -e "${Y}M A K E${Z}"

case "$from" in

        initial) echo -e "${bY}${K}initial${Z}"
                # confirm_or_exit "Start"
                mkdir -p "${dest_dir}"
                ;&

        sqlite) echo -e "${bY}${K}sqlite${Z}"
                echo -e "${Y}R E S T O R E${Z}"
                pushd "${src_dir}" > /dev/null || exit

                echo -e "${Y}wn stub${Z}"
                if [ -n "$module1" ]; then
                    pushd "$module1" > /dev/null || exit
                        chmod +x ./restore-sqlite.sh
                        ./restore-sqlite.sh -y -d "${dest_db}"
                    popd > /dev/null || exit
                fi
                for m in $other_modules; do
                    echo -e "${Y}${m}${Z}"
                    pushd "${m}" > /dev/null || exit
                    chmod +x ./restore-sqlite.sh
                    ./restore-sqlite.sh -y -r "${dest_db}"
                    popd > /dev/null || exit
                done

                popd > /dev/null || exit
                ;&

        sqlitex) echo -e "${bY}${K}sqlitex${Z}"
                echo -e "${Y}A D D${Z}"
                for sql in ${xsql}; do
                    sqlite3 -init "sql/${sql}.sql" "${dest_db}" .quit
                done

                echo -e "${Y}S E A L${Z}"
                ./meta.sh "${dest_db}" "${suffix:1}/sql/build"
                echo -e "${Y}V A C U U M ${Z}"
                sqlite3 "${dest_db}" 'VACUUM'
                ;&

       copy)    echo -e "${bY}${K}copy${Z}"
                echo -e "${Y}C O P Y ${Z}"
                echo -e "${bB}${W}${db} -> ${semantikos_db}${Z}"
                cp "${dest_db}" "${dest_semantikos_db}"
                ;&

       indexes) echo -e "${Y}indexes${Z}"
                echo -e "${Y}I N D E X E S${Z}"
                unwanted_indexes=$(collect_indexes "${src_dir}")
                for index in ${unwanted_indexes}; do
                      echo "drop ${index}"
                      sqlite3 "${dest_semantikos_db}" "DROP INDEX ${index};"
                done
                for index in ${add_indexes}; do
                      echo "drop ${index}"
                      sqlite3 -init "sql/indexes-${index}-sqlite.sql" "${dest_semantikos_db}" .quit
                done
                ;&

       columns) echo -e "${Y}columns${Z}"
                echo -e "${Y}C O L U M N S${Z}"
                for tc in ${drop_cols_from_tables}; do
                   IFS='#' read -ra table_column <<< "$tc";
                   t="${table_column[0]}"
                   c="${table_column[1]}"
                   sql="ALTER TABLE ${t} DROP COLUMN $c;"
                   sqlite3 "${dest_semantikos_db}" "$sql"
                done
                ;&

       textsearch) echo -e "${Y}textsearch${Z}"
                echo -e "${Y}A D D   T E X T S E A R C H   A N D    V I E W   I N   N O N - D I S T   D B${Z}"
                for ts in ${textsearch_keys}; do
                    sqlite3 -init "sql/textsearch-${ts}-sqlite.sql" "${dest_semantikos_db}" .quit
                done
                sqlite3 -init "sql/views-wn-sqlite.sql" "${dest_semantikos_db}" .quit
                ;&

       prepack) echo -e "${Y}prepack${Z}"
                echo -e "${Y}V A C U U M ${Z}"
                sqlite3 "${dest_semantikos_db}" 'VACUUM'
                ;&

       pack)    echo -e "${Y}pack${Z}"
                echo -e "${Y}P A C K${Z}"
                pushd "${dest_dir}" > /dev/null || exit
                zip -r "${semantikos_db}.zip" "${semantikos_db}"
                popd > /dev/null || exit
                ;&

       md5size) echo -e "${Y}pack${Z}"
                echo -e "${Y}M D 5 / S I Z E${Z}"
                pushd "${dest_dir}" > /dev/null
                  files="${semantikos_db} ${semantikos_db_zip}"
                  echo "md5 and size for ${files}"
                  for f in ${files}; do
                    md5sum "${f}"          > "${f}".md5
                    stat -c '%s %n' "${f}"
                  done
                  md5sum ${files}          > "distrib${suffix}.md5"
                  stat -c '%s %n' ${files} > "distrib${suffix}.size"
                  ls -1hs ${files}         > "distrib${suffix}.hsize"
                  echo -e "${G}"
                  cat "distrib${suffix}.hsize"
                  echo -e "${Z}"
                popd > /dev/null
                ;&
       final)
                pwd
                if [ -e "${dest_db}" ]; then
                  mv "${dest_db}" dist/
                  fi
                ;;

       params) echo -e "${bY}${K}params${Z}"
                 echo "params $1 $2 $3 $4"
                 ;&

       dump) echo -e "${bY}${K}dump${Z}"
                dump
                ;;

       *) echo -e "${R}Illegal op '$from'${Z}"
                ;;
esac