#!/bin/bash
#
# Copyright (c) 2026. Bernard Bou.
# 16/12/2026
#

set -eo pipefail
on_err() {
	local exit_code=$?
	local line_no=${BASH_LINENO[0]}
	local source_file=${BASH_SOURCE[1]}
  local source_file=${BASH_SOURCE[1]}
  echo "Error in ${source_file}, line ${line_no} (exit code: ${exit_code})."
}
trap on_err ERR

# C O N S T S

modules="fn"
tables="
annosets
coretypes
corpuses
cxns
documents
fegrouprealizations
ferealizations
ferealizations_valenceunits
fes_excluded
fes_fegrouprealizations
fes_required
fes_semtypes
fes
fetypes
framerelations
frames_related
frames_semtypes
frames
gftypes
governors_annosets
governors
labelitypes
labels
labeltypes
layers
layertypes
lexemes
lexunits_governors
lexunits_semtypes
lexunits
grouppatterns
grouppatterns_annosets
grouppatterns_patterns
poses
pttypes
semtypes
semtypes_supers
sentences
subcorpuses_sentences
subcorpuses
valenceunits_annosets
valenceunits
words
"

thisdir=$(dirname "$(readlink -m "$0")")
sqldir="${thisdir}/sql"
dbtype=sqlite

# C O L O R S

export R='\u001b[31m'
export G='\u001b[32m'
export B='\u001b[34m'
export Y='\u001b[33m'
export M='\u001b[35m'
export C='\u001b[36m'
export Z='\u001b[0m'

# M A I N

if [ "$1" == "-y" ]; then
	silent=true
	[ "$#" -eq 0 ] || shift
else
  echo -e "${Y}Restore utility for ${dbtype}${Z}"
  read -r -p "Are you sure? [y/N] " response
  case "$response" in
	[yY][eE][sS] | [yY]) ;;
	*) exit 1 ;;
  esac
fi

# D E L E T E (PARAM 1)

dbdelete=
if [ "$1" == "-d" ]; then
	dbdelete=true
	[ "$#" -eq 0 ] || shift
	if [[ "${silent}" != "true" ]]; then
		echo -e "${R}The -d switch will delete an existing database with this name${Z}"
		read -r -p "Are you sure you want to delete an existing database ? [y/N] " response
		case "$response" in
		[yY][eE][sS] | [yY]) ;;
		*) exit 2 ;;
		esac
fi
fi

# D A T A B A S E (PARAM 2)

db="$1"
if [ -z "${db}" ]; then
	read -r -p "Enter ${dbtype} database name: " db
fi
if [[ "${db}" != *.sqlite ]]; then
	db="${db}.sqlite"
fi
export db

# F U N C T I O N S

pragmas_quick="PRAGMA synchronous=OFF;
PRAGMA count_changes=OFF;
PRAGMA journal_mode=MEMORY;
PRAGMA temp_store=MEMORY;
PRAGMA auto_vacuum=NONE;
PRAGMA automatic_index=OFF;"

pragmas_default="PRAGMA synchronous=FULL;
PRAGMA count_changes=OFF;
PRAGMA journal_mode=DELETE;
PRAGMA temp_store=OFF;
PRAGMA auto_vacuum=NONE;
PRAGMA automatic_index=OFF;"

begin="BEGIN TRANSACTION;"

commit="COMMIT TRANSACTION;"

tempdir=$(mktemp -d /tmp/sqlite.XXXXXXXXX)

function to_temp() {
	local sqlfile="$1"
	local base
	base="$(basename "${sqlfile}")"
	echo "${tempdir}/${base}"
}

function fast() {
	local sqlfile="$1" # can be or include *
	local base
	base="$(basename "${sqlfile}")"
	local sqlfile2="${tempdir}/${base}"
	printf '%s\n%s\n%s\n%s\n%s' "${pragmas_quick}" "${begin}" "$(cat "${sqlfile}")" "${commit}" "${pragmas_default}"
}

function fast_to_temp() {
	local sqlfile="$1" # can be or include *
	local tempfile
	tempfile=$(to_temp "${sqlfile}")
	fast "${sqlfile}" >"${tempfile}"
	echo "${tempfile}"
}

function process() {
	local sqlfile="$1"
	local op="$2"
	if [ ! -e "${sqlfile}" ]; then
		echo -e "${R}${sqlfile} does not exist${Z}"
		return
	fi
	local base
	base="$(basename "${sqlfile}")"
	#echo "${base}"
	case ${op} in
	create | index | reference | data)
		sqlite3 -bail -init "${sqlfile}" "${db}" .quit 2>>LOG || echo -e "${R}FAILED ${sqlfile}${Z}" 2>>LOG || echo -e "${R}FAILED ${sqlfile}${Z}"
		;;
	other | *)
		local sqlfile2
		sqlfile2=$(fast_to_temp "${sqlfile}")
		sqlite3 -bail -init "${sqlfile2}" "${db}" .quit 2>>LOG || echo -e "${R}FAILED ${sqlfile}${Z}" 2>>LOG || echo -e "${R}FAILED ${sqlfile}${Z}"
		;;
	esac
}

function dbexists() {
	test -e "${db}"
	return $? 
}

function deletedb() {
	echo -e "${M}delete ${db}${Z}"
	rm -f "${db}"
}

function createdb() {
	echo -e "${M}create ${db}${Z}"
	touch "${db}"
}

# R U N

echo -e "${M}restoring ${db}${Z}"

#database
if [[ "${dbdelete}" == "true" ]]; then
	deletedb
fi
if dbexists; then
  echo -e "${R}A database exists with this name. Use the -d switch to delete it.${Z}"
  exit 1
else
	createdb
fi

# modules
for m in ${modules}; do
	echo -e "${C}${m}${Z}"
	for op in create data index reference; do
		echo -e "${M}${op}${Z}"
		case ${op} in
			data) 
			dir="${sqldir}/${op}"
				suffix=
				;;
		create | index | reference)
		 		dir="${sqldir}/${dbtype}/${op}"
				suffix="-${op}"
		 		;;
		esac
		for table in ${tables}; do
			f="${dir}/${table}${suffix}.sql"
			if [ ! -e "${f}" ] && [ "${op}" == "reference" ]; then
			  continue
			fi
			echo -e "sql=${Y}$(basename "${f}")${Z}"
			process "${f}" "${op}"
		done
	done
done
