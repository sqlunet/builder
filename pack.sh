#!/bin/bash

set -e

# S O U R C E S

source define_colors.sh
source define_build.sh

# P A R A M S

# Usage modules                  dbtag        dbdir
# Usage [bnc|sn|vn|pb|sl|fn|pm]  oewn2X|other sql|other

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
if [ "$1" == "--wn31" ]; then
  dataset="-31"
  [ "$#" -eq 0 ] || shift
fi

dbmodules="$1"
[ "$#" -eq 0 ] || shift
if [ -z "${dbmodules}" ] || [ "${dbmodules}" == "all" ]; then
  dbmodules="bnc sn vn pb sl fn su pm"
fi

dbtag=$1
[ "$#" -eq 0 ] || shift
if [ -z "${dbtag}" ]; then
  case "$dataset" in
    '-plus') dbtag="oewn${TAG}${dataset}";;
    '-base') dbtag="oewn${TAG}${dataset}";;
    '-31') dbtag="wn${TAG31}";;
  esac
fi

dbdir=$1
[ "$#" -eq 0 ] || shift
if [ -z "${dbdir}" ]; then
  dbdir=sql${dataset}
fi

version=$1
[ "$#" -eq 0 ] || shift
if [ -z "${version}" ]; then
  version="${BUILD}"
fi

# D I R S

distdir=$(readlink -m "dist/${dbtag}")
mkdir -p "${distdir}"

# M A I N

echo -e "${C}packing ${Y}${dbtag}${Z}"
echo "ant pack with dbtag=${dbtag}"

for dbmodule in ${dbmodules}; do
  pushd "${dbmodule}" > /dev/null || exit
    wd=$(readlink -m .)
    rm -f /*.zip
    echo -e "${Y}${wd}${Z}"
    for dbdata in data data_resolved data_updated; do
      echo -e "${M}${dbmodule} ${dbdata} ${dbtag} ${dbdir}${Z}"

      ant -quiet -f ../make-dist-sql.xml -Dbasedir="${wd}" -Ddbmodule="${dbmodule}" -Ddbdata=${dbdata} -Ddbdir="${dbdir}" -Ddbtag="${dbtag}" -Dversion="${version}"

      target1="${dbdir}/${dbmodule}-${dbdata}-${dbtag}-mysql-${version}.zip"
      target2="${dbdir}/${dbmodule}-${dbdata}-${dbtag}-sqlite-${version}.zip"
      for t in "${target1}" "${target2}"; do
      	t2=$(readlink -m "${t}")
      	ln -sf "${t2}" "${distdir}"
      	echo -e "${G}${t}${Z}"
      done
    done
  popd > /dev/null
done
