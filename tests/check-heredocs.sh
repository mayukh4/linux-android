#!/usr/bin/env bash
# Fail if an unquoted heredoc contains a backtick or an unescaped $( ... ).
#
# Both scripts write their launchers with unquoted heredocs (<< EOF, not
# << 'EOF') so install-time values like ${TERMUX_PREFIX} get baked in. The
# catch: command substitution inside the body also runs at install time, and
# bash does not care that the line is a comment in the *generated* script.
# A comment quoting `termux-x11` in backticks once started an X server in the
# middle of the install and hung it forever at step 9 (issues #7, #10).
#
# Usage: tests/check-heredocs.sh [file.sh ...]   (default: ./*.sh)

set -o pipefail
[ $# -eq 0 ] && set -- ./*.sh

status=0
for f in "$@"; do
    awk -v file="$f" '
        # Count the backslashes right before position i in s.
        function bs_before(s, i,   n) {
            n = 0
            while (i > 1 && substr(s, i - 1, 1) == "\\") { n++; i-- }
            return n
        }
        BEGIN { in_doc = 0; bad = 0 }
        in_doc {
            line = $0
            if (strip_tabs) sub(/^\t+/, "", line)
            if (line == delim) { in_doc = 0; next }
            for (i = 1; i <= length($0); i++) {
                c = substr($0, i, 1)
                hit = ""
                if (c == "`" && bs_before($0, i) % 2 == 0) hit = "backtick"
                if (c == "$" && substr($0, i + 1, 1) == "(" && substr($0, i + 2, 1) != "(" \
                    && bs_before($0, i) % 2 == 0) hit = "unescaped $("
                if (hit != "") {
                    printf "%s:%d: %s inside unquoted heredoc <<%s (started line %d) runs at install time:\n    %s\n", \
                        file, NR, hit, delim, start, $0
                    bad = 1
                    break
                }
            }
            next
        }
        # Heredoc start: <<WORD or <<-WORD, with an unquoted delimiter.
        # Skips <<< here-strings, comment lines and quoted delimiters.
        $0 !~ /^[ \t]*#/ && match($0, /<<-?[ \t]*[A-Za-z_][A-Za-z0-9_]*/) {
            if (substr($0, RSTART + 2, 1) == "<" || (RSTART > 1 && substr($0, RSTART - 1, 1) == "<")) next
            op = substr($0, RSTART, RLENGTH)
            strip_tabs = (op ~ /^<<-/)
            delim = op
            sub(/^<<-?[ \t]*/, "", delim)
            in_doc = 1
            start = NR
        }
        END { exit bad }
    ' "$f" || status=1
done

if [ "$status" -eq 0 ]; then
    echo "check-heredocs: OK ($*)"
fi
exit "$status"
