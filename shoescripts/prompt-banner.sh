#!/bin/sh
# prompt-banner.sh — a vector-graphics prompt banner for shoeterm/foot.
#
# Replaces your shell prompt with a graphic card: user@host, current directory,
# git branch (if any), and the time — with "$ " appearing inline at the end of
# the banner's first row, ready for typing.
#
#   Try it:   ./bld/debug/foot sh -c '. ./prompt-banner.sh; exec bash'
#   Use it:   add to ~/.bashrc:   . /path/to/prompt-banner.sh
#
# Honours the same env switches as the other userland scripts:
#   PROMPT_BANNER_FORCE=1   always draw graphics (even when $TERM isn't foot)
#   PROMPT_BANNER_PLAIN=1   never draw graphics (plain PS1 unchanged)
#
# How inline "$ " works: sixel emission leaves the cursor at the banner's last
# row (sixel.c:sixel_emit_image). We then set PS1 to contain cursor-up + cursor-
# right escape sequences wrapped in \[...\] so readline treats them as zero-width.
# Bash displays PS1, the cursor jumps to the banner's first row / right edge, and
# "$ " appears there. Line editing and history are unaffected.

# ---- capability gate (PLAIN beats FORCE, like shoestring/shoelace) ----------
__pb_graphics_ok() {
    [ -n "$PROMPT_BANNER_PLAIN" ] && return 1
    [ -n "$PROMPT_BANNER_FORCE" ] && return 0
    [ -t 1 ] || return 1                 # not a tty (redirected) -> no banner
    case "$TERM" in
        foot | foot-* | *-foot | *foot* | *ghostty*) return 0 ;;
    esac
    return 1
}

# ---- one-time cell-size probe (pixels per cell) -----------------------------
# Absolute pixel coords assume a cell size; ask foot for its real one via
# ESC[16t -> ESC[6;h;w t. Query /dev/tty so it works with redirected stdin.
# Fall back to ~8x16. Done once at source time, not per prompt.
__PB_CW=8; __PB_CH=16
__pb_probe_cells() {
    old=`stty -g </dev/tty 2>/dev/null` || return
    stty raw -echo min 0 time 2 </dev/tty 2>/dev/null
    printf '\033[16t' >/dev/tty
    resp=`dd bs=1 count=20 </dev/tty 2>/dev/null`
    stty "$old" </dev/tty 2>/dev/null
    h=`printf '%s' "$resp" | sed -n 's/.*\[6;\([0-9]*\);\([0-9]*\)t.*/\1/p'`
    w=`printf '%s' "$resp" | sed -n 's/.*\[6;\([0-9]*\);\([0-9]*\)t.*/\2/p'`
    [ -n "$h" ] && __PB_CH=$h
    [ -n "$w" ] && __PB_CW=$w
}

# ---- the banner ------------------------------------------------------------
# Kept deliberately cheap (no awk gradient loops) because it runs every prompt.
# Card is a fixed pixel size on a transparent canvas, sized snugly in cells.
__pb_draw() {
    status=$?                            # preserve $? for the rest of PROMPT_COMMAND

    # dynamic bits
    branch=`git symbolic-ref --quiet --short HEAD 2>/dev/null \
        || git rev-parse --short HEAD 2>/dev/null`
    clock=`date +%H:%M`
    who="$USER@${HOSTNAME%%.*}"
    wd="${PWD##*/}"                                        # basename of cwd only
    [ -z "$wd" ] && wd="/"                               # root edge case
    [ "$status" = 0 ] && dot='#38e0ff' || dot='#ff5277'   # ok=cyan, error=red

    # card geometry — oy+CH must fit in one cell row (≤ __PB_CH)
    ox=2; oy=0; CW=480; CH=15
    cols=$(( (ox + CW + __PB_CW - 1) / __PB_CW ))
    rows=$(( (oy + CH + __PB_CH - 1) / __PB_CH ))   # = 1

    # horizontal layout: positions computed from right so branch/clock don't clash
    text_y=12
    clk_x=$(( ox + CW - ${#clock} * __PB_CW - 8 ))
    branch_x=$(( clk_x - (${#branch} + 5) * __PB_CW - 12 ))
    lbl_x=$(( ox + 26 ))
    path_x=$(( lbl_x + (${#who} + 1) * __PB_CW ))

    {
        printf '\033P>g\n'
        printf 'size %d %d\n' "$cols" "$rows"
        printf 'bg none\n'

        # panel + thin left accent bar
        printf 'pen #1b1230e8\n';  printf 'rrectf %d %d %d %d 3\n' "$ox" "$oy" "$CW" "$CH"
        printf 'pen %s\n' "$dot";  printf 'rrectf %d 2 4 11 2\n'    $((ox+3))

        # status dot
        printf 'pen %s\n' "$dot";  printf 'circf %d %d 3\n' $((ox+16)) $((CH/2))

        # user@host (bright) + :path (muted) on one line
        printf 'pen #ffffff\n';    printf 'text %d %d %s\n' "$lbl_x"  "$text_y" "$who"
        printf 'pen #6878a0\n';    printf 'text %d %d :%s\n' "$path_x" "$text_y" "$wd"

        # git branch (cyan, right of centre)
        [ -n "$branch" ] && {
            printf 'pen #8be9fd\n'; printf 'text %d %d git:%s\n' "$branch_x" "$text_y" "$branch"
        }

        # clock (muted purple, right-aligned)
        printf 'pen #b8a8e8\n';    printf 'text %d %d %s\n' "$clk_x" "$text_y" "$clock"

        printf '\033\\'
    } 2>/dev/null

    # Sixel pipeline leaves cursor on the banner's last row; \n moves one line below.
    # PS1 then moves the cursor back UP to the banner's first row and RIGHT past the
    # image width — "$ " appears inline at the end of the banner. The escape sequences
    # are wrapped in \[...\] so readline treats them as zero-width (line editing safe).
    printf '\n'
    PS1='\[\e['"${rows}"'A\e['"${cols}"'C\]\$ '

    return $status
}

# ---- wire-up ---------------------------------------------------------------
if __pb_graphics_ok; then
    __pb_probe_cells
    # Prepend to any existing PROMPT_COMMAND rather than clobbering it.
    case ";$PROMPT_COMMAND;" in
        *";__pb_draw;"*) : ;;                       # already installed
        *) PROMPT_COMMAND="__pb_draw${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
    esac
fi
