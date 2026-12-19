#!/bin/bash

set -Eeo pipefail
on_err() {
  local exit_code=$?
  local line_no=${BASH_LINENO[0]}
  local source_file=${BASH_SOURCE[1]}
  echo "Error in ${source_file}, line ${line_no} (exit code: ${exit_code})."
}
trap on_err ERR

# -compat
# outdir
# indir
# files*: external sql template file names, if none they are taken from resources

JAR=sqlunet-builder.jar
JAR=$(readlink -m "${JAR}")

source define_colors.sh

# dataset
dataset='-plus'
if [ "$1" == "--plus" ]; then
  dataset="-plus"
  [ "$#" -eq 0 ] || shift
fi
if [ "$1" == "--base" ]; then
  dataset="-base"
  [ "$#" -eq 0 ] || shift
fi
if [ "$1" == "--31" ]; then
  dataset="-31"
  [ "$#" -eq 0 ] || shift
fi

# -compat
if [ "$1" == "-compat" ]; then
  compatswitch="-compat"
  shift
  echo -e "${Y}compat mode${Z}"
else
  compatswitch=
fi

# module
module="$1"
if [ "${module}" == "" ]; then
  echo "No module. You may use 'all'."
  exit 1
fi
shift
modules="${module}"
if [ "${modules}" == "all" ]; then
  modules="bnc sn vn pb sl fn su pm"
  echo "All modules: ${modules}"
fi

# outdir
outbase="$1"
if [ "${outbase}" == "" ]; then
  outbase="sql${dataset}"
fi
[ "$#" -eq 0 ] || shift

# inputs
indir="$1"
[ "$#" -eq 0 ] || shift
inputs="$*"

for module in ${modules}; do
  echo -e "${Y}${module}${Z}"
  if [ "${outbase}" != "" ]; then
     outdir="${module}/${outbase}"
  else
    outdir="${outbase}"
  fi

  # inputs
  if [ "${inputs}" != "" ]; then
    # specified sqls
    for sql in ${inputs}; do
      echo -e "${M}${sql}/${type}${Z}"
      echo java -ea -cp "${JAR}" org.semantikos.common.SchemaGenerator ${compatswitch} "${module}" "${outdir}" "${indir}" "${sql}"
    done
  else
    # all sqls
    echo -e "${C}$(readlink -f "${outdir}")${Z}"
    for db in mysql sqlite; do
      for type in create index reference anchor cleanup views; do
        echo -e "${M}${db}/${type}${Z}"
        java -ea -cp "${JAR}" org.semantikos.common.SchemaGenerator ${compatswitch} "${module}" "${outdir}/${db}/${type}" "${db}/${type}" "$@"
      done
    done
  fi
done
