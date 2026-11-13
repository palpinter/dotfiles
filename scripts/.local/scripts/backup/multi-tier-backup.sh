#!/bin/bash
# Multi-tier backup system
set -uo pipefail

HOSTNAME=$(hostname)
BACKUP_LOG="$HOME/.local/backups/logs/backup-$(date +%Y%m%d_%H%M%S).log"
SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=10)
NAS_MOUNT="/srv/nas"            # QNAP 192.168.50.30:/Backup – mounted (systemd automount) on gadamer only
NAS_ROOT="$NAS_MOUNT/backups"
BORG_PATTERNS="$HOME/.config/borg/patterns.lst"   # what tier 2 backs up (roots + excludes), see the client guide 8.2
BORG_PASSFILE="$HOME/.config/borg/passphrase"     # also in the vault: backup/borg-gadamer-nas.txt
ANITA_REPO="/srv/nas-anita"                          # anita-pc pushes here (append-only via ssh); we prune/compact/check it
ANITA_PASSFILE="$HOME/.config/borg/anita-passphrase" # also in the vault: backup/borg-anita-pc-nas.txt
ANITA_MAX_AGE_DAYS=9                                 # anita-pc pushes weekly; older than this = the push is failing
RC=0

log() { echo "$*" | tee -a "$BACKUP_LOG"; }

log "🔄 Multi-Tier Backup System"
log "============================"
log "Machine: $HOSTNAME"
log "Date: $(date)"
log ""

# Tier 1: Git. Everything pushed to GitHub/GitLab is mirrored into Forgejo on murakami (pull mirrors, 8 h);
# repos without a public remote are pushed to Forgejo (org "local"). This step only checks and pushes those.
log "📡 Tier 1: Git (Forgejo mirrors on murakami)"
if ssh "${SSH_OPTS[@]}" murakami true 2>/dev/null; then
    if "$HOME/.local/scripts/project/git-repo-status.sh" 2>&1 | tee -a "$BACKUP_LOG" | grep -E '^(⚠️|❌|📊)' ; then :; fi
    if [ "${PIPESTATUS[0]}" -eq 0 ]; then log "✅ Git tier OK"; else log "❌ Git tier: a push to Forgejo failed (see log)"; RC=1; fi
    log "📁 Documents are synced to murakami by Syncthing (real-time, versioned there)"
else
    log "❌ VPS not reachable"; RC=1
fi

# Tier 2: NAS – a borg repository, only on the machine that mounts the QNAP (gadamer). The XDG folders there are
# the Syncthing copies of every machine, so one NAS node covers the whole fleet's documents. Kódtár is not included:
# every repo lives on GitHub/GitLab and in the Forgejo mirrors (tier 1).
log ""
log "🏠 Tier 2: NAS (borg → $NAS_ROOT)"
if mountpoint -q "$NAS_MOUNT"; then
    export BORG_REPO="$NAS_ROOT" BORG_PASSCOMMAND="cat $BORG_PASSFILE"
    if borg create --stats --compression zstd,3 --exclude-caches --one-file-system \
         --patterns-from "$BORG_PATTERNS" "::{hostname}-{now:%Y-%m-%d_%H%M}" >> "$BACKUP_LOG" 2>&1; then
        log "  ✅ borg create: $(grep -E '^This archive:' "$BACKUP_LOG" | tail -1 | sed 's/  */ /g')"
    else
        log "  ❌ borg create failed (see log)"; RC=1
    fi
    if borg prune --glob-archives "$HOSTNAME-*" --keep-daily 7 --keep-weekly 4 --keep-monthly 6 >> "$BACKUP_LOG" 2>&1 \
       && borg compact >> "$BACKUP_LOG" 2>&1; then
        log "  ✅ prune 7d/4w/6m + compact"
    else
        log "  ❌ prune/compact failed (see log)"; RC=1
    fi
    if [ "$(date +%d)" = "01" ]; then   # monthly integrity check of the whole repository
        if borg check >> "$BACKUP_LOG" 2>&1; then log "  ✅ monthly borg check"; else log "  ❌ borg check FAILED"; RC=1; fi
    fi
    log "✅ NAS archives: $(borg list --short --last 3 2>/dev/null | tr '\n' ' ')"

    # anita-pc repo: the client only creates archives (append-only key), retention is enforced here.
    # anita-pc pushes weekly (Sun 23:00, rate-limited over its mobile link); its daily backups go to a local SSD.
    if [ -f "$ANITA_PASSFILE" ] && [ -f "$ANITA_REPO/config" ]; then
        export BORG_REPO="$ANITA_REPO" BORG_PASSCOMMAND="cat $ANITA_PASSFILE"
        # borg 1.2+ hides *.checkpoint archives from `borg list` unless asked, so list them explicitly (oldest first)
        if ANITA_ALL="$(borg list --consider-checkpoints --format '{name}{TAB}{time:%s}{NL}' 2>/dev/null)"; then
            ANITA_LIST_OK=1
        else
            ANITA_LIST_OK=0
        fi
        ANITA_LAST="$(tail -n1 <<< "$ANITA_ALL" | cut -f1)"
        ANITA_DONE="$(grep -v $'\.checkpoint\t' <<< "$ANITA_ALL" || true)"
        ANITA_DONE_LAST="$(tail -n1 <<< "$ANITA_DONE" | cut -f1)"
        ANITA_DONE_AGE=$(( ( $(date +%s) - $(tail -n1 <<< "$ANITA_DONE" | cut -f2 | grep . || date +%s) ) / 86400 ))
        # prune deletes *.checkpoint archives when no finished archive exists yet, which would throw away a
        # resumable first run – so only maintain the repo when the newest archive is a finished one
        if [ "$ANITA_LIST_OK" -eq 0 ]; then
            if [ -e "$ANITA_REPO/lock.exclusive" ]; then
                log "  ℹ️  anita-pc repo is locked (backup in progress) – check and maintenance skipped today"
            else
                log "  ❌ anita-pc: borg list failed – repository not readable"; RC=1
            fi
        elif [ -z "$ANITA_LAST" ] || [[ "$ANITA_LAST" == *.checkpoint ]]; then
            log "  ℹ️  anita-pc: newest archive is ${ANITA_LAST:-none} (run unfinished or none yet) – maintenance skipped"
        elif borg with-lock "$ANITA_REPO" true 2>/dev/null; then
            if borg prune --glob-archives "anita-pc-*" --keep-daily 7 --keep-weekly 4 --keep-monthly 6 >> "$BACKUP_LOG" 2>&1 \
               && borg compact >> "$BACKUP_LOG" 2>&1; then
                log "  ✅ anita-pc prune 7d/4w/6m + compact"
            else
                log "  ❌ anita-pc prune/compact failed (see log)"; RC=1
            fi
            if [ "$(date +%d)" = "01" ]; then
                if borg check >> "$BACKUP_LOG" 2>&1; then log "  ✅ anita-pc monthly borg check"; else log "  ❌ anita-pc borg check FAILED"; RC=1; fi
            fi
        else
            log "  ℹ️  anita-pc repo is locked (backup in progress) – maintenance skipped today"
        fi
        # health: a finished archive must exist and be at most ANITA_MAX_AGE_DAYS old (weekly push + slack)
        if [ "$ANITA_LIST_OK" -eq 1 ]; then
            if [ -z "$ANITA_DONE_LAST" ]; then
                log "❌ anita-pc: no finished archive in $ANITA_REPO ($(grep -c . <<< "$ANITA_ALL") checkpoint(s), newest: ${ANITA_LAST:-none})"; RC=1
            elif [ "$ANITA_DONE_AGE" -gt "$ANITA_MAX_AGE_DAYS" ]; then
                log "❌ anita-pc: newest finished archive $ANITA_DONE_LAST is $ANITA_DONE_AGE days old (limit $ANITA_MAX_AGE_DAYS)"; RC=1
            else
                log "✅ anita-pc archives: $(tail -n3 <<< "$ANITA_DONE" | cut -f1 | tr '\n' ' ')($ANITA_DONE_AGE days old)"
            fi
        fi
    fi
else
    log "ℹ️  No NAS mounted on this machine – gadamer backs up its Syncthing copies of the XDG folders for everyone"
fi

log ""
log "Backup process finished (exit code $RC)"
exit $RC
