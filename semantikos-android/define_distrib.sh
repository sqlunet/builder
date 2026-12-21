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
        echo "sql extra keys: ${xsql}"
        echo "drop cols from tables: ${drop_cols_from_tables}"
        for tc in ${drop_cols_from_tables}; do IFS='#' read -ra t_c <<< "$tc"; echo "  col ${t_c[1]} in table ${t_c[0]}"; done
        echo "add index keys: ${add_indexes}"
        echo "text search keys: ${textsearch_keys}"
        echo "view keys: ${view}"
        echo "source trim sql: ${source_trim}"
 }

case "$1" in

'Xn')
        export short="$1"
        export dest_dir='DB'
        export basedb='sqlunetx'
        export module1='wn'
        export other_modules='bnc fn pb vn sl sn pm su'
        export xsql='pm sources'
        export drop_cols_from_tables='vn_words#word pb_words#word fn_words#word bnc_bncs#word bnc_convtasks#word bnc_imaginfs#word bnc_spwrs#word'
        export add_indexes='all'
        export textsearch_keys="wn sn vn fn"
        ;;

'xn')
        export short="$1"
        export dest_dir='db'
        export basedb='sqlunet'
        export module1='wn'
        export other_modules='bnc fn pb vn sl sn pm'
        export xsql='pm sources'
        export drop_cols_from_tables='vn_words#word pb_words#word fn_words#word bnc_bncs#word bnc_convtasks#word bnc_imaginfs#word bnc_spwrs#word'
        export add_indexes='all'
        export textsearch_keys="wn sn vn fn"
        ;;

'ewn'|'oewn')
        export short="$1"
        export dest_dir='db-ewn'
        export basedb='sqlunet-ewn'
        export module1='wn'
        export other_modules='bnc'
        export drop_cols_from_tables='bnc_bncs#word bnc_convtasks#word bnc_imaginfs#word bnc_spwrs#word'
        export add_indexes='wn'
        export textsearch_keys="wn"
        export source_trim="name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'Open English Namenet' AND name <> 'BNC' AND name <> 'SyntagNet'"
        export view='views-wn-sqlite.sql'
        ;;

'wn')
        export short="$1"
        export dest_dir='db-wn'
        export basedb='sqlunet-wn'
        export module1='wn'
        export other_modules='bnc'
        export xsql='sources'
        export drop_cols_from_tables='bnc_bncs#word bnc_convtasks#word bnc_imaginfs#word bnc_spwrs#word'
        export add_indexes='wn'
        export textsearch_keys="wn"
        export source_trim="name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'BNC' AND name <> 'SyntagNet'"
        ;;

'sn')
        export short="$1"
        export dest_dir='db-sn'
        export basedb='sqlunet-sn'
        export module1='wn'
        export other_modules='bnc sn'
        export xsql='sources'
        export drop_cols_from_tables="sn_syntagms#sensekey1 sn_syntagms#sensekey2 bnc_bncs#word bnc_convtasks#word bnc_imaginfs#word bnc_spwrs#word"
        export add_indexes=''
        export textsearch_keys="wn sn"
        export source_trim="name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'Open English Namenet' AND name <> 'SyntagNet' AND name <> 'BNC'"
         ;;

'vn')
        export short="$1"
        export dest_dir='db-vn'
        export basedb='sqlunet-vn'
        export module1='wn'
        export other_modules='bnc vn pb'
        export xsql='sources'
        export drop_cols_from_tables='vn_words#word pb_words#word bnc_bncs#word bnc_convtasks#word bnc_imaginfs#word bnc_spwrs#word'
        export textsearch_keys="vn"
        export add_indexes='vn'
        export source_trim="name <> 'WordNet' AND name <> 'Open English Wordnet' AND name <> 'Open English Namenet' AND name <> 'VerbNet' AND name <> 'PropBank' AND name <> 'SyntagNet'"
        ;;

'fn')
        export short="$1"
        export dest_dir='db-fn'
        export basedb='sqlunet-fn'
        export module1='fn'
        export other_modules=''
        export xsql='sources'
        export add_indexes='fn'
        export textsearch_keys="fn fn2"
        export add_indexes=''
        export source_trim="name <> 'FrameNet'"
        ;;

*)      echo 'Illegal value'
        ;;
esac