#!/bin/bash

source define_colors.sh

JAR=semantikos-builder.jar
JAR=$(readlink -m "${JAR}")

function generate()
{
	local what=$1
	local from=$2
	local to=$3
	echo -e "${M}${what} from=${from} to=${to}${Z}"
	pushd legacy > /dev/null || exit
	java -cp "${JAR}" org.semantikos.legacy.LegacyModule legacy.properties "${what}" from="${from}" to="${to}"
        popd  > /dev/null || exit
}

generate sensekeys 30
generate synsets 30 31
generate synsets 30 XX
