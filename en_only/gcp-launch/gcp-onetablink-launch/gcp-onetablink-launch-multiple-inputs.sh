#! /usr/bin/env bash
# fname: gcp-onetablink-launch-multiple-inputs.sh
# descpt: open onetablinks in Google Chrome (portable) with fzf list from external file, or STDIN
# 20261201 v1
# last: 20261201
# ---

# === GLOBALS ===
# SRCDIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
unset llist
declare -A llist
unset num_selected
num_selected=0

GCPCMD=/c/Program\ Files/Google\ Chrome\ Portable/GoogleChromePortable.exe

# === FUNCTIONS ===
usage() {
	printf "[!] usage:\n"
	printf "    gcp-onetablink-launch-multiple-inputs <'*onetab*txt' file>\n"
	printf "    ... or ...\n"
	printf "    cat <some_path>/*onetab*txt | gcp-onetablink-launch-multiple-inputs\n\n"
}

FZFCMD() {
	# fzf -e --reverse
	fzf -e --reverse --height=50% --border=rounded
}

load_gcp_onetablinks_data_from_file() {
	data="${1}"
	while IFS= read -r LINE; do
		if [ "${#LINE}" -lt 2 ]; then
			continue
		fi

		converted_line="$(echo "$LINE" | sed -e 's/\([^ ]\+\) | \(.*\)/\1;\2/' -e 's/([[:digit:]]\+) //' -e '/\S/!d')"
		url=${converted_line%%;*}
		dscr=${converted_line#*;}

		llist["${url}"]="${dscr}"

	done < "${data}"
}

load_gcp_onetablinks_data_from_stdin() {
	while IFS= read -r LINE; do
		if [ "${#LINE}" -lt 2 ]; then
			continue
		fi

		converted_line="$(echo "$LINE" | sed -e 's/\([^ ]\+\) | \(.*\)/\1;\2/' -e 's/([[:digit:]]\+) //' -e '/\S/!d')"
		url=${converted_line%%;*}
		dscr=${converted_line#*;}

		llist["${url}"]="${dscr}"
	done
}

gcp_onetablink_launch() {
	selection=$( (for descrp in "${llist[@]}"; do echo "${descrp}"; done; echo '----'; echo 'Quit') | FZFCMD ) #v4

	#v4
	if [ "${selection}" == "" ]; then
		printf "[!] nothing selected\n\n"
		exit 0
	fi

	if  [ "${selection}" == "----" ]; then
		return
	fi

	if [ "${selection}" == "Quit" ]; then
		if [ "${num_selected}" -eq 0 ]; then
			printf "[!] nothing selected\n\n"
		fi
		printf "\n"
		exit 0
	fi

	# run
	for URL in "${!llist[@]}"; do
		if [[ "${llist["${URL}"]}" =~ "${selection}" ]]; then #v8
			printf "[i] selected: %s\n" "${selection}" #v4
			# cygstart "${gcpCMD}" "${URL}"
			# (nohup ${gcpCMD} "${URL}" &) > /dev/null 2>&1
			(nohup cygstart "${GCPCMD}" "${URL}" &) > /dev/null 2>&1
			((num_selected++))
		fi
	done
}

# === MAIN ===
if [ $# -eq 0 ] && [ -p /dev/stdin ]; then
	load_gcp_onetablinks_data_from_stdin
elif [ $# -eq 1 ]; then
	fjl="$1"
	if [ ! -f "${fjl}" ]; then
		printf "%s\n\n" "[e] No such file: ${fjl}"
		exit
	fi
	if [[ ! "${fjl,,}" =~ 'onetab' ]]; then
		read -r -p "[?] confirm input file is in onetab format (y/n) " ans
		if [ "${ans,,}" != 'y' ]; then
			exit 1
		fi
	fi
	load_gcp_onetablinks_data_from_file "${fjl}"
else
	usage
	exit
fi


while true; do
	gcp_onetablink_launch
done

printf "\n"

