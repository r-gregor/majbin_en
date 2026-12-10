#! /usr/bin/env bash
# fname: update-fname-in-all-sh-files-to-actual-filenames.sh
# descpt: update fname in all bash scripts (sh-files)  in currdir to actual filename
# 20261210 v1
# last: 20261210
# ---

grep ' * fname' ./**sh
read -r -p "[?] ok?"

for FFF in *sh; do echo $FFF; sed -n "s/ \* fname: .*/ * fname: $FFF/p" $FFF; done
read -r -p "[?] ok?"

for FFF in *sh; do echo $FFF; grep ' * fname' $FFF; sed -n "s/ \* fname: .*/ * fname: $FFF/p" $FFF; done
read -r -p "[?] ok?"

for FFF in *sh; do sed -i "s/ \* fname: .*/ * fname: $FFF/" $FFF; done
for FFF in *sh; do echo $FFF; grep ' * fname' $FFF; sed -n "s/ \* fname: .*/ * fname: $FFF/p" $FFF; done

