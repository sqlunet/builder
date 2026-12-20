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

function dump(){
        echo "short: ${short}"
        echo "dest dir: ${dest_dir}"
        echo "base db: ${basedb}"
        echo "module1: ${module1}"
        echo "other module: ${other_modules}"
        echo "xsql: ${xsql}"
        echo "drop tables: ${drop_tables}"
        echo "add indexes: ${add_indexes}"
        echo "textsearch: ${tss}"
}

case "$1" in

'Xn')
        export short="$1"
        export dest_dir='DB'
        export basedb='sqlunetx'
        export module1='wn'
        export other_modules='bnc fn pb vn sl sn pm su'
        export xsql='pm sources'
        export drop_tables='vn_words pb_words fn_words'
        export add_indexes='all'
        export tss="wn sn vn fn"
        ;;

'xn')
        export short="$1"
        export dest_dir='db'
        export basedb='sqlunet'
        export module1='wn'
        export other_modules='bnc fn pb vn sl sn pm'
        export xsql='pm sources'
        export drop_tables='vn_words pb_words fn_words bnc_bncs bnc_convtasks bnc_imaginfs bnc_spwrs'
        export add_indexes='all'
        export tss="wn sn vn fn"
        ;;

'ewn'|'oewn')
        export short="$1"
        export dest_dir='db-ewn'
        export basedb='sqlunet-ewn'
        export module1='wn'
        export other_modules='bnc'
        export drop_tables='bnc_bncs bnc_convtasks bnc_imaginfs bnc_spwrs'
        export add_indexes='wn'
        export tss="wn"
        export source_trim='DELETE FROM sources WHERE name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'Open English Namenet' AND name <> 'BNC' AND name <> 'SyntagNet''
        export view='views-wn-sqlite.sql'
        ;;

'wn')
        export short="$1"
        export dest_dir='db-wn'
        export basedb='sqlunet-wn'
        export module1='wn'
        export other_modules='bnc'
        export xsql='sources'
        export drop_tables='bnc_bncs bnc_convtasks bnc_imaginfs bnc_spwrs'
        export add_indexes='wn'
        export tss="wn"
        export source_trim='DELETE FROM sources WHERE name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'BNC' AND name <> 'SyntagNet''
        ;;

'sn')
        export short="$1"
        export dest_dir='db-sn'
        export basedb='sqlunet-sn'
        export module1='wn'
        export other_modules='bnc sn'
        export xsql='sources'
        export drop_tables='bnc_bncs bnc_convtasks bnc_imaginfs bnc_spwrs'
        export add_indexes=''
        export tss="wn sn"
        export source_trim='DELETE FROM sources WHERE name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'Open English Namenet' AND name <> 'SyntagNet' AND name <> 'BNC''
      	export drop_column="ALTER TABLE sn_syntagms DROP COLUMN sensekey1;"
	      export drop_column2="ALTER TABLE sn_syntagms DROP COLUMN sensekey2;"
        ;;

'vn')
        export short="$1"
        export dest_dir='db-vn'
        export basedb='sqlunet-vn'
        export module1='wn'
        export other_modules='bnc vn'
        export xsql='sources'
        export drop_tables='vn_words pb_words bnc_bncs bnc_convtasks bnc_imaginfs bnc_spwrs'
        export tss="vn"
        export add_indexes='vn'
        export source_trim='DELETE FROM sources WHERE name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'Open English Namenet' AND name <> 'VerbNet' AND name <> 'PropBank' AND name <> 'SyntagNet''
      	export drop_column="ALTER TABLE vn_words DROP COLUMN word;"
 	      export drop_column2="ALTER TABLE pb_words DROP COLUMN word;"
        ;;

'fn')
        export short="$1"
        export dest_dir='db-fn'
        export basedb='sqlunet-fn'
        export module1='fn'
        export other_modules=''
        export xsql='sources'
        export add_indexes='fn'
        export tss="fn fn2"
        export add_indexes=''
        export source_trim='DELETE FROM sources WHERE name <> 'FrameNet''
        ;;

*)      echo 'Illegal value'
        ;;
esac