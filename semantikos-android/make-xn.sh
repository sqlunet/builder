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

# P A R A M S

# plus, base, 31
dataset="$1"
dataset="${dataset:2}"
if [ -z "$dataset" ]; then
	dataset='plus'
fi

tag=$2
if [ -z "${tag}" ]; then
	echo "define tag as 2nd param"
	exit 2
fi

version=$3
if [ -z "${version}" ]; then
	echo "define version as 3rd param"
	exit 3
fi

# D I R S

src_dir="data/${dataset}"
dest_dir='db'

# F I L E S

db='sqlunet.sqlite'
dest_db=$(readlink -m "${dest_dir}/${db}")
semantikos_db='sqlunet.db'
semantikos_db_zip="${semantikos_db}.zip"

dest_semantikos_db="${dest_dir}/${semantikos_db}"
dest_semantikos_db_zip="${dest_dir}/${semantikos_db_zip}"

module1="wn"
other_modules="bnc fn pb vn sl sn pm su"
modules="$module1 $other_modules"

# C O L L E C T   I N D I C E S

function collect_indexes() {
  local unzipped_dir="$1"
  for m in $modules; do
    awk 'match($0, /`[^`]*`/) { print substr($0, RSTART, RLENGTH) }' "${unzipped_dir}"/${m}/sql/sqlite/index/*.sql
    done
}

# R U N

echo -e "${Y}R E S T O R E${Z}"
pushd "${src_dir}" > /dev/null || exit

  echo -e "${Y}wn stub${Z}"
  pushd "$module1" > /dev/null || exit
  chmod +x ./restore-sqlite.sh
  ./restore-sqlite.sh -y -d "${dest_db}"
  popd > /dev/null || exit

  for m in $other_modules; do
    echo -e "${Y}${m}${Z}"
    pushd ${m} > /dev/null || exit
    chmod +x ./restore-sqlite.sh
    ./restore-sqlite.sh -y -r "${dest_db}"
    popd > /dev/null || exit
  done

popd > /dev/null || exit

echo -e "${Y}A D D${Z}"
sqlite3 -init "sql/pm.sql" "${dest_db}" .quit
sqlite3 -init "sql/sources.sql" "${dest_db}" .quit

echo -e "${Y}S E A L${Z}"
./meta.sh "${dest_db}" "wn/sql/build"

echo -e "${Y}V A C U U M ${Z}"
sqlite3 "${dest_db}" 'VACUUM'


echo -e "${Y}C O P Y ${Z}"
echo "${bY}${K}db=${dest_db}${Z}"
cp "${dest_db}" "${dest_dir}/${semantikos_db}"

# echo -e "${Y}T R I M${Z}"
# for t in bnc_bncs bnc_convtasks bnc_imaginfs bnc_spwrs vn_words pb_words fn_words; do
# 	sqlite3 "${dest_db}" "ALTER TABLE ${t} DROP COLUMN word;"
# done

echo -e "${Y}I N D I C E S${Z}"
unwanted_indices=$(collect_indexes "${src_dir}")
for index in ${unwanted_indices}; do
  echo "drop ${index}${Z}"
  sqlite3 "${dest_db}" "DROP INDEX ${index};"
  done
sqlite3 -init "sql/indexes-all-sqlite.sql" "${dest_db}" .quit

echo -e "${Y}A D D   T E X T S E A R C H   A N D    V I E W   I N   N O N - D I S T   D B${Z}"
sqlite3 -init "sql/textsearch-wn-sqlite.sql" "${dest_db}" .quit
sqlite3 -init "sql/textsearch-sn-sqlite.sql" "${dest_db}" .quit
sqlite3 -init "sql/textsearch-vn-sqlite.sql" "${dest_db}" .quit
sqlite3 -init "sql/textsearch-fn-sqlite.sql" "${dest_db}" .quit
sqlite3 -init "sql/views-wn-sqlite.sql" "${dest_db}" .quit

exit

echo -e "${Y}P A C K${Z}"
pushd ${dest_dir} > /dev/null || exit
zip -r "${semantikos_db}.zip" "${semantikos_db}"
popd > /dev/null || exit

echo -e "${Y}M D 5 / S I Z E${Z}"
pushd ${dest_dir} > /dev/null
files="${semantikos_db} ${semantikos_db_zip}"
echo "md5 and size for ${files}"
for f in ${files}; do
	md5sum "${f}" > "${f}".md5
	stat -c '%s %n' "${f}"
done
md5sum "${files}" > distrib.md5
stat -c '%s %n' "${files}" > distrib.size
ls -1hs "${files}" > distrib.hsize
echo -e "${G}"
cat distrib.hsize
echo -e "${Z}"
popd > /dev/null

mv "${dest_db}" dist/
