#!/bin/bash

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
