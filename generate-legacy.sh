#!/bin/bash

set -Eeo pipefail
on_err() {
  local exit_code=$?
  local line_no=${BASH_LINENO[0]}
  local source_file=${BASH_SOURCE[1]}
  echo "Error in ${source_file}, line ${line_no} (exit code: ${exit_code})."
}
trap on_err ERR

source define_colors.sh

JAR=sqlunet-builder.jar
JAR=$(readlink -m "${JAR}")

function generate()
{
	local what="$1"
	local src="$2"
  local from="$3"
	local to="$4"
	echo -e "${M}${what} from=${from} to=${to}${Z}"
	pushd legacy > /dev/null || exit
	java -cp "${JAR}" org.semantikos.legacy.LegacyModule legacy-"${src}".properties "${what}" from="${from}" to="${to}"
        popd  > /dev/null || exit
}

generate sensekeys wn   30
generate synsets   wn   30 31
generate synsets   oewn 30 XX
