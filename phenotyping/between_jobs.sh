#!/usr/bin/env bash
# Write each reviewer job's consensus file as soon as BOTH small models have finished that task,
# so the reviewer only reads the IDs they disagreed on. Safe to run repeatedly -- every block
# no-ops unless the script is there, both jobs are complete, and the file is not already written.
# Meant to run alongside the queue, e.g. from your own crontab:
#   */5 * * * * /ABS/PATH/phenotyping/between_jobs.sh >> /ABS/PATH/phenotyping/runtime/interim.log 2>&1
set -uo pipefail

PY_DIR="$HOME/llama.cpp_dev/phenotyping/python/between_jobs"
RESULTS="/data/models/results"
INPUTS="/data/models/inputs"
<<<<<<< HEAD
=======
NONIBD_INPUTS="/data/models/nonIBD_inputs"
>>>>>>> vinci_repo/master

# Source data transferred from VINCI. SET THESE for this box.
BUCKETS="/data/models/ibd_csv_data/note_buckets"
PATH_CSV="/data/models/ibd_csv_data/pathReports/colo_pathReports_IBDPts_2026-07-15.csv.gz"
CPT_CSV="/data/models/ibd_csv_data/CPT/colo_CPT_IBDPts_2026-07-15.csv.gz"
<<<<<<< HEAD
EGD_PATH_CSV="/data/models/ibd_csv_data/pathReports/egd_pathReports_IBDPts_2026-07-15.csv.gz"
EGD_CPT_CSV="/data/models/ibd_csv_data/CPT/egd_CPT_IBDPts_2026-07-15.csv.gz"
=======

# NON_IBD Source data transferred from VINCI. SET THESE for this box.
NONIBD_BUCKETS="/data/models/nonIBD_csv_data/note_buckets"
NONIBD_PATH_CSV="/data/models/nonIBD_csv_data/pathReports/colo_pathReports_nonIBDPts_2026-07-15.csv.gz"
NONIBD_CPT_CSV="/data/models/nonIBD_csv_data/CPT/colo_CPT_nonIBDPts_2026-07-15.csv.gz"

# EGD Source data transferred from VINCI (sub-sampled cohort)
EGD_BUCKETS="/data/models/be_eac_csv_data/note_buckets_subSampledPts"
EGD_PATH_CSV="/data/models/be_eac_csv_data/pathReports/egd_pathReports_subSampledPts_2026-07-15.csv.gz"
EGD_CPT_CSV="/data/models/be_eac_csv_data/CPT/egd_CPT_subSampledPts_2026-07-15.csv.gz"
>>>>>>> vinci_repo/master

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }

# job_done <outdir> <idfile> -- true when every ID in idfile already appears in outdir's
# output_*.txt. Same read as run_one.sh: the ID is the LAST tab field, or the one before a
# NO_GRAMMAR sentinel. An Error row counts as done, exactly as normal resume treats it.
job_done() {
    local outdir="$1" idfile="$2" remaining
    [ -f "$idfile" ] || return 1
    shopt -s nullglob; local outs=( "$outdir"/output_*.txt ); shopt -u nullglob
    [ "${#outs[@]}" -gt 0 ] || return 1
    remaining="$(awk -F'\t' '
        FNR==NR { ids[$0]=1; next }
        { id = ($NF=="NO_GRAMMAR") ? $(NF-1) : $NF; if (id in ids) seen[id]=1 }
        END { n=0; for (k in ids) if (!(k in seen)) n++; print n }
    ' "$idfile" "${outs[@]}")"
    [ "$remaining" -eq 0 ]
}

# has_consensus <outdir> -- true once skip_consensus_*.py has written its file there.
has_consensus() {
    shopt -s nullglob; local f=( "$1"/output_consensus*.txt ); shopt -u nullglob
    [ "${#f[@]}" -gt 0 ]
}

# inputs_built <indir> -- true once a preprocessing step finished cleanly. The marker, not
# inputs_1.txt, is the sentinel: the extractors stream their output, so a killed run leaves a
# partial inputs file that would otherwise look complete and never be rebuilt.
inputs_built() { [ -f "$1/.built" ]; }

# Run python scripts when the inference is done
if [ -f "$PY_DIR/skip_consensus_crc.py" ] \
   && job_done "$RESULTS/crc_free_text/gemma4-26-A4-nonThinking/rep1"  "$INPUTS/crc_free_text/IDs_1.txt" \
   && job_done "$RESULTS/crc_free_text/qwen3.6-35-A3-nonThinking/rep2" "$INPUTS/crc_free_text/IDs_2.txt" \
   && ! has_consensus "$RESULTS/crc_free_text_rerun/gemma4-31B-thinking/rep3"; then
# run python script:
log "crc_free_text: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_crc.py" --path1 /data/models/results/crc_free_text/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/crc_free_text/qwen3.6-35-A3-nonThinking/rep2 --out-dir /data/models/results/crc_free_text_rerun/gemma4-31B-thinking/rep3
fi

<<<<<<< HEAD
if [ -f "$PY_DIR/skip_consensus_ibd.py" ] \
   && job_done "$RESULTS/ibd/gemma4-26-A4-nonThinking/rep1"  "$INPUTS/ibd/IDs_1.txt" \
   && job_done "$RESULTS/ibd/qwen3.6-35-A3-nonThinking/rep2" "$INPUTS/ibd/IDs_2.txt" \
   && ! has_consensus "$RESULTS/ibd_rerun/gemma4-31B-thinking/rep3"; then
log "ibd: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_ibd.py" --path1 /data/models/results/ibd/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/ibd/qwen3.6-35-A3-nonThinking/rep2 --out-dir /data/models/results/ibd_rerun/gemma4-31B-thinking/rep3
=======
# non-IBD CRC free text
if [ -f "$PY_DIR/skip_consensus_crc.py" ] \
   && job_done "$RESULTS/nonIBD_crc_free_text/gemma4-26-A4-nonThinking/rep1"  "$NONIBD_INPUTS/crc_free_text/IDs_1.txt" \
   && job_done "$RESULTS/nonIBD_crc_free_text/qwen3.6-35-A3-nonThinking/rep2" "$NONIBD_INPUTS/crc_free_text/IDs_2.txt" \
   && ! has_consensus "$RESULTS/nonIBD_crc_free_text_rerun/gemma4-31B-thinking/rep3"; then
# run python script:
log "nonIBD_crc_free_text: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_crc.py" --path1 /data/models/results/nonIBD_crc_free_text/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/nonIBD_crc_free_text/qwen3.6-35-A3-nonThinking/rep2 --out-dir /data/models/results/nonIBD_crc_free_text_rerun/gemma4-31B-thinking/rep3
fi


if [ -f "$PY_DIR/skip_consensus_ibd.py" ] \
   && job_done "$RESULTS/ibd/gemma4-26-A4-nonThinking/rep1"  "$INPUTS/ibd/IDs_1.txt" \
   && job_done "$RESULTS/ibd/qwen3.6-35-A3-nonThinking/rep2" "$INPUTS/ibd/IDs_2.txt" \
   && ! has_consensus "$RESULTS/ibd_rerun/gemma4-31B-nonThinking/rep3"; then
log "ibd: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_ibd.py" --path1 /data/models/results/ibd/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/ibd/qwen3.6-35-A3-nonThinking/rep2 --out-dir /data/models/results/ibd_rerun/gemma4-31B-nonThinking/rep3
>>>>>>> vinci_repo/master
fi

# colonoscopy timing runs BOTH models on rep 1 (chunk mode), so both read IDs_1.txt
if [ -f "$PY_DIR/skip_consensus_colonoscopy_timing.py" ] \
   && job_done "$RESULTS/colonoscopy_timing/gemma4-26-A4-nonThinking/rep1"  "$INPUTS/colonoscopy_timing/IDs_1.txt" \
   && job_done "$RESULTS/colonoscopy_timing/qwen3.6-35-A3-nonThinking/rep1" "$INPUTS/colonoscopy_timing/IDs_1.txt" \
<<<<<<< HEAD
   && ! has_consensus "$RESULTS/colonoscopy_timing_rerun/gemma4-31B-thinking/rep1"; then
log "colonoscopy_timing: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_colonoscopy_timing.py" --path1 /data/models/results/colonoscopy_timing/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/colonoscopy_timing/qwen3.6-35-A3-nonThinking/rep1 --out-dir /data/models/results/colonoscopy_timing_rerun/gemma4-31B-thinking/rep1
fi

=======
   && ! has_consensus "$RESULTS/colonoscopy_timing_rerun/gemma4-31B-nonThinking/rep1"; then
log "colonoscopy_timing: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_colonoscopy_timing.py" --path1 /data/models/results/colonoscopy_timing/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/colonoscopy_timing/qwen3.6-35-A3-nonThinking/rep1 --out-dir /data/models/results/colonoscopy_timing_rerun/gemma4-31B-nonThinking/rep1
fi

# nonIBD colonoscopy timing runs BOTH models on rep 1 (chunk mode), so both read IDs_1.txt
if [ -f "$PY_DIR/skip_consensus_colonoscopy_timing.py" ] \
   && job_done "$RESULTS/nonIBD_colonoscopy_timing/gemma4-26-A4-nonThinking/rep1"  "$NONIBD_INPUTS/colonoscopy_timing/IDs_1.txt" \
   && job_done "$RESULTS/nonIBD_colonoscopy_timing/qwen3.6-35-A3-nonThinking/rep1" "$NONIBD_INPUTS/colonoscopy_timing/IDs_1.txt" \
   && ! has_consensus "$RESULTS/nonIBD_colonoscopy_timing_rerun/gemma4-31B-nonThinking/rep1"; then
log "nonIBD_colonoscopy_timing: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_colonoscopy_timing.py" --path1 /data/models/results/nonIBD_colonoscopy_timing/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/nonIBD_colonoscopy_timing/qwen3.6-35-A3-nonThinking/rep1 --out-dir /data/models/results/nonIBD_colonoscopy_timing_rerun/gemma4-31B-nonThinking/rep1
fi


>>>>>>> vinci_repo/master
if [ -f "$PY_DIR/skip_consensus_colectomy.py" ] \
   && job_done "$RESULTS/colectomy/gemma4-26-A4-nonThinking/rep1"  "$INPUTS/colectomy/IDs_1.txt" \
   && job_done "$RESULTS/colectomy/qwen3.6-35-A3-nonThinking/rep2" "$INPUTS/colectomy/IDs_2.txt" \
   && ! has_consensus "$RESULTS/colectomy_rerun/gemma4-31B-thinking/rep3"; then
log "colectomy: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_colectomy.py" --path1 /data/models/results/colectomy/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/colectomy/qwen3.6-35-A3-nonThinking/rep2 --out-dir /data/models/results/colectomy_rerun/gemma4-31B-thinking/rep3
fi

<<<<<<< HEAD
=======
# NON-IBD colectomy
if [ -f "$PY_DIR/skip_consensus_colectomy.py" ] \
   && job_done "$RESULTS/nonIBD_colectomy/gemma4-26-A4-nonThinking/rep1"  "$NONIBD_INPUTS/colectomy/IDs_1.txt" \
   && job_done "$RESULTS/nonIBD_colectomy/qwen3.6-35-A3-nonThinking/rep2" "$NONIBD_INPUTS/colectomy/IDs_2.txt" \
   && ! has_consensus "$RESULTS/nonIBD_colectomy_rerun/gemma4-31B-thinking/rep3"; then
log "nonIBD_colectomy: both models done -> writing consensus"
python "$PY_DIR/skip_consensus_colectomy.py" --path1 /data/models/results/nonIBD_colectomy/gemma4-26-A4-nonThinking/rep1 --path2 /data/models/results/nonIBD_colectomy/qwen3.6-35-A3-nonThinking/rep2 --out-dir /data/models/results/nonIBD_colectomy_rerun/gemma4-31B-thinking/rep3
fi


>>>>>>> vinci_repo/master
# colonoscopy_report_yn -> colonoscopy_details_extraction. Turn the gate's Yes answers into a whitelist, then
# assemble one input per colonoscopy EVENT from the whitelisted reports + the pathology and CPT
# CSVs. Unlike the consensus blocks this one takes tens of minutes, so it holds a lock: cron
# fires every 5 minutes and the sentinel is only written at the end.
YN_OUT="$RESULTS/colonoscopy_report_yn/gemma4-26-A4-nonThinking/rep1"
EVENT_IN="$INPUTS/colonoscopy_details_extraction"
if [ -f "$PY_DIR/extract_colonoscopy_event.py" ] \
   && job_done "$YN_OUT" "$INPUTS/colonoscopy_report_yn/IDs_1.txt" \
   && ! inputs_built "$EVENT_IN"; then
(
    flock -n 9 || { log "colonoscopy_details_extraction: build already running, skipping"; exit 0; }
    log "colonoscopy_report_yn: gate done -> building whitelist + colonoscopy_details_extraction inputs"
    mkdir -p "$EVENT_IN"
<<<<<<< HEAD
    awk -F'\t' '$1=="Answer: Yes" { print ($NF=="NO_GRAMMAR" ? $(NF-1) : $NF) }' \
=======
    awk -F'\t' '$1 ~ /^Answer: Yes/ { print ($NF=="NO_GRAMMAR" ? $(NF-1) : $NF) }' \
>>>>>>> vinci_repo/master
        "$YN_OUT"/output_*.txt | sort -u > "$EVENT_IN/whitelist.txt"
    log "  whitelist: $(wc -l < "$EVENT_IN/whitelist.txt") of $(cat "$YN_OUT"/output_*.txt | wc -l) gate answers"
    python "$PY_DIR/extract_colonoscopy_event.py" \
        --buckets   "$BUCKETS" \
        --path-csv  "$PATH_CSV" \
        --cpt-csv   "$CPT_CSV" \
        --whitelist "$EVENT_IN/whitelist.txt" \
        --out-dir   "$EVENT_IN" \
      && touch "$EVENT_IN/.built" \
      && log "colonoscopy_details_extraction: inputs built"
) 9>"$INPUTS/.colonoscopy_details_extraction.lock"
fi

<<<<<<< HEAD
# egd_report_yn -> egd_details_extraction. Same shape as the colonoscopy block above: turn the
# gate's Yes answers into a whitelist, then assemble one input per EGD EVENT from the whitelisted
# reports + the pathology and CPT CSVs. A whitelisted report with no CPT/pathology seeds its own
# event, so an outside or unbilled EGD documented only in a note is kept. Holds a lock; the
# sentinel is written only at the end.
EGD_YN_OUT="$RESULTS/egd_report_yn/gemma4-26-A4-nonThinking/rep1"
EGD_EVENT_IN="$INPUTS/egd_details_extraction"
if [ -f "$PY_DIR/extract_egd_event.py" ] \
   && job_done "$EGD_YN_OUT" "$INPUTS/egd_report_yn/IDs_1.txt" \
   && ! inputs_built "$EGD_EVENT_IN"; then
(
    flock -n 9 || { log "egd_details_extraction: build already running, skipping"; exit 0; }
    log "egd_report_yn: gate done -> building whitelist + egd_details_extraction inputs"
    mkdir -p "$EGD_EVENT_IN"
    # Prefix match, not $1=="Answer: Yes": the saved gate response can carry a trailing
    # end-of-turn token (e.g. "Answer: Yes<turn|>"), which an exact match would miss.
    awk -F'\t' '$1 ~ /^Answer: Yes/ { print ($NF=="NO_GRAMMAR" ? $(NF-1) : $NF) }' \
        "$EGD_YN_OUT"/output_*.txt | sort -u > "$EGD_EVENT_IN/whitelist.txt"
    log "  whitelist: $(wc -l < "$EGD_EVENT_IN/whitelist.txt") of $(cat "$EGD_YN_OUT"/output_*.txt | wc -l) gate answers"
    python "$PY_DIR/extract_egd_event.py" \
        --buckets   "$BUCKETS" \
        --path-csv  "$EGD_PATH_CSV" \
        --cpt-csv   "$EGD_CPT_CSV" \
        --whitelist "$EGD_EVENT_IN/whitelist.txt" \
        --out-dir   "$EGD_EVENT_IN" \
      && touch "$EGD_EVENT_IN/.built" \
      && log "egd_details_extraction: inputs built"
) 9>"$INPUTS/.egd_details_extraction.lock"
fi

# ibd reviewer -> crohns_montreal. Once the ibd reviewer has settled every patient, route the
# Crohn's patients to a focused Montreal-location task (L1/L2/L3 +/- L4). A patient is routed if
# ANY of the three models -- the reviewer or either small model -- called them Crohn's (union,
# recall-favoring). The router reuses the ibd note excerpts (replicate 3, the reviewer's own
# view), filtered to that set. Holds a lock; the sentinel is written only at the end.
IBD_REVIEWER="$RESULTS/ibd_rerun/gemma4-31B-thinking/rep3"
MONTREAL_IN="$INPUTS/crohns_montreal"
if [ -f "$PY_DIR/route_crohns_montreal.py" ] \
   && job_done "$IBD_REVIEWER" "$INPUTS/ibd/IDs_3.txt" \
   && ! inputs_built "$MONTREAL_IN"; then
(
    flock -n 9 || { log "crohns_montreal: build already running, skipping"; exit 0; }
    log "ibd reviewer done -> routing Crohn's patients to crohns_montreal inputs"
    python "$PY_DIR/route_crohns_montreal.py" \
        --reviewer-dir "$IBD_REVIEWER" \
        --path1        "$RESULTS/ibd/gemma4-26-A4-nonThinking/rep1" \
        --path2        "$RESULTS/ibd/qwen3.6-35-A3-nonThinking/rep2" \
        --ibd-inputs   "$INPUTS/ibd" \
        --replicate    3 \
        --out-dir      "$MONTREAL_IN" \
      && touch "$MONTREAL_IN/.built" \
      && log "crohns_montreal: inputs built"
) 9>"$INPUTS/.crohns_montreal.lock"
fi

# colectomy + crc -> colectomy_crc. Once BOTH the colectomy and CRC reviewers are done, find the
# patients with a colectomy surgery-year within +/-1 of a CRC diagnosis-year (union across all
# three sources per task) and re-extract a colectomy+CRC timeline from the buckets for them, so a
# downstream task can classify the relationship (colectomy_for_crc / crc_found_at_colectomy /
# unrelated). Holds a lock; the sentinel is written only at the end.
COLECTOMY_CRC_IN="$INPUTS/colectomy_crc"
if [ -f "$PY_DIR/route_colectomy_crc.py" ] \
   && job_done "$RESULTS/colectomy_rerun/gemma4-31B-thinking/rep3"      "$INPUTS/colectomy/IDs_3.txt" \
   && job_done "$RESULTS/crc_free_text_rerun/gemma4-31B-thinking/rep3"  "$INPUTS/crc_free_text/IDs_3.txt" \
   && ! inputs_built "$COLECTOMY_CRC_IN"; then
(
    flock -n 9 || { log "colectomy_crc: build already running, skipping"; exit 0; }
    log "colectomy + crc reviewers done -> routing same-year colectomy+CRC patients"
    python "$PY_DIR/route_colectomy_crc.py" \
        --colectomy-dirs "$RESULTS/colectomy_rerun/gemma4-31B-thinking/rep3" \
                         "$RESULTS/colectomy/gemma4-26-A4-nonThinking/rep1" \
                         "$RESULTS/colectomy/qwen3.6-35-A3-nonThinking/rep2" \
        --crc-dirs       "$RESULTS/crc_free_text_rerun/gemma4-31B-thinking/rep3" \
                         "$RESULTS/crc_free_text/gemma4-26-A4-nonThinking/rep1" \
                         "$RESULTS/crc_free_text/qwen3.6-35-A3-nonThinking/rep2" \
        --buckets  "$BUCKETS" \
        --out-dir  "$COLECTOMY_CRC_IN" \
      && touch "$COLECTOMY_CRC_IN/.built" \
      && log "colectomy_crc: inputs built"
) 9>"$INPUTS/.colectomy_crc.lock"
fi
=======
# NON_IBD
# colonoscopy_report_yn -> colonoscopy_details_extraction. Turn the gate's Yes answers into a whitelist, then
# assemble one input per colonoscopy EVENT from the whitelisted reports + the pathology and CPT
# CSVs. Unlike the consensus blocks this one takes tens of minutes, so it holds a lock: cron
# fires every 5 minutes and the sentinel is only written at the end.
YN_OUT="$RESULTS/nonIBD_colonoscopy_report_yn/gemma4-26-A4-nonThinking/rep1"
EVENT_IN="$NONIBD_INPUTS/colonoscopy_details_extraction"
if [ -f "$PY_DIR/extract_colonoscopy_event.py" ] \
   && job_done "$YN_OUT" "$NONIBD_INPUTS/colonoscopy_report_yn/IDs_1.txt" \
   && ! inputs_built "$EVENT_IN"; then
(
    flock -n 9 || { log "nonIBD_colonoscopy_details_extraction: build already running, skipping"; exit 0; }
    log "nonIBD_colonoscopy_report_yn: gate done -> building whitelist + colonoscopy_details_extraction inputs"
    mkdir -p "$EVENT_IN"
    awk -F'\t' '$1 ~ /^Answer: Yes/ { print ($NF=="NO_GRAMMAR" ? $(NF-1) : $NF) }' \
        "$YN_OUT"/output_*.txt | sort -u > "$EVENT_IN/whitelist.txt"
    log "  whitelist: $(wc -l < "$EVENT_IN/whitelist.txt") of $(cat "$YN_OUT"/output_*.txt | wc -l) gate answers"
    python "$PY_DIR/extract_colonoscopy_event.py" \
        --buckets   "$NONIBD_BUCKETS" \
        --path-csv  "$NONIBD_PATH_CSV" \
        --cpt-csv   "$NONIBD_CPT_CSV" \
        --whitelist "$EVENT_IN/whitelist.txt" \
        --out-dir   "$EVENT_IN" \
      && touch "$EVENT_IN/.built" \
      && log "nonIBD_colonoscopy_details_extraction: inputs built"
) 9>"$NONIBD_INPUTS/.colonoscopy_details_extraction.lock"
fi

# EGD_report_yn -> EGD detailed extraction
# Same/similar to colonoscopy detailed extraction above
EGD_YN_OUT="$RESULTS/egd_report_yn/gemma4-26-A4-nonThinking/rep1"
EGD_EVENT_IN="$INPUTS/egd_detailed_extraction"
if [ -f "$PY_DIR/extract_egd_event.py" ] \
	&& job_done "$EGD_YN_OUT" "$INPUTS/egd_report_yn/IDs_1.txt" \
	&& ! inputs_built "$EGD_EVENT_IN"; then
(
	flock -n 9 || { log "egd_detailed_extraction: build already running, skipping"; exit 0; }
	log "egd_report_yn: gate done -> building whitelist + egd_detailed_extraction inputs"
	mkdir -p "$EGD_EVENT_IN"
	# Allow "Answer: Yes<end of turn>" to match as yes by matching on the prefix
	awk -F'\t' '$1 ~ /^Answer: Yes/ { print ($NF=="NO_GRAMMAR" ? $(NF-1) : $NF) }' \
		"$EGD_YN_OUT"/output_*.txt | sort -u > "$EGD_EVENT_IN/whitelist.txt"
	log "  whitelist: $(wc -l < "$EGD_EVENT_IN/whitelist.txt") of $(cat "$EGD_YN_OUT"/output_*.txt | wc -l) gate answers"
	python "$PY_DIR/extract_egd_event.py" \
		--buckets "$EGD_BUCKETS" \
		--path-csv "$EGD_PATH_CSV" \
		--cpt-csv "$EGD_CPT_CSV" \
		--whitelist "$EGD_EVENT_IN/whitelist.txt" \
		--out-dir "$EGD_EVENT_IN" \
		&& touch "$EGD_EVENT_IN/.built" \
		&& log "egd_detailed_extraction: inputs built"
) 9>"$INPUTS/.egd_detailed_extraction.lock"
fi

# Send all crohns phenotypes to separately get run through montreal location prompt
REVIEWER="$RESULTS/ibd_rerun/gemma4-31B-nonThinking/rep3"
MONTREAL_IN="$INPUTS/crohns_montreal"
if [ -f "$PY_DIR/route_crohns_montreal.py" ] \
	&& job_done "$REVIEWER" "$INPUTS/ibd/IDs_3.txt" \
	&& ! inputs_built "$MONTREAL_IN"; then
(
	flock -n 9 || { log "crohns_montreal: build already running, skipping"; exit 0; }
	log "ibd reviewer done -> routing any Crohn's patients to crohns_montreal inputs"
	python "$PY_DIR/route_crohns_montreal.py" \
		--reviewer-dir "$REVIEWER" \
		--path1 "$RESULTS/ibd/gemma4-26-A4-nonThinking/rep1" \
		--path2 "$RESULTS/ibd/qwen3.6-35-A3-nonThinking/rep2" \
		--ibd-inputs "$INPUTS/ibd" \
		--replicate 3 \
		--out-dir "$MONTREAL_IN" \
		&& touch "$MONTREAL_IN/.built" \
		&& log "crohns_montreal: inputs built"
) 9>"$INPUTS/.crohns_montreal.lock"
fi

# CRC-colectomy harmonization
CRC_COL_IN="$INPUTS/colectomy_crc"
if [ -f "$PY_DIR/route_colectomy_crc.py" ] \
	&& job_done "$RESULTS/colectomy_rerun/gemma4-31B-thinking/rep3" "$INPUTS/colectomy/IDs_3.txt" \
	&& job_done "$RESULTS/crc_free_text_rerun/gemma4-31B-thinking/rep3" "$INPUTS/crc_free_text/IDs_3.txt" \
	&& ! inputs_built "$CRC_COL_IN"; then
(
	flock -n 9 || { log "colectomy_crc: build already running, skipping"; exit 0; }
	log "colectomy + crc reviewers done -> routing same-year colectomy+CRC patients"
	python "$PY_DIR/route_colectomy_crc.py" \
		--colectomy-dirs "$RESULTS/colectomy_rerun/gemma4-31B-thinking/rep3" \
			"$RESULTS/colectomy/gemma4-26-A4-nonThinking/rep1" \
			"$RESULTS/colectomy/qwen3.6-35-A3-nonThinking/rep2" \
		--crc-dirs "$RESULTS/crc_free_text_rerun/gemma4-31B-thinking/rep3" \
			"$RESULTS/crc_free_text/gemma4-26-A4-nonThinking/rep1" \
			"$RESULTS/crc_free_text/qwen3.6-35-A3-nonThinking/rep2" \
		--buckets "$BUCKETS" \
		--out-dir "$CRC_COL_IN" \
		&& touch "$CRC_COL_IN/.built" \
		&& log "colectomy_crc: inputs built"
) 9>"$INPUTS/.colectomy_crc.lock"
fi

# Non-IBD CRC colectomy harmonization
NONIBD_CRC_COL_IN="$NONIBD_INPUTS/colectomy_crc"
if [ -f "$PY_DIR/route_colectomy_crc.py" ] \
	&& job_done "$RESULTS/nonIBD_colectomy_rerun/gemma4-31B-thinking/rep3" "$NONIBD_INPUTS/colectomy/IDs_3.txt" \
	&& job_done "$RESULTS/nonIBD_crc_free_text_rerun/gemma4-31B-thinking/rep3" "$NONIBD_INPUTS/crc_free_text/IDs_3.txt" \
	&& ! inputs_built "$NONIBD_CRC_COL_IN"; then
(
	flock -n 9 || { log "NON-IBD_colectomy_crc: build already running, skipping"; exit 0; }
	log "NON-IBD colectomy + crc reviewers done -> routing same-year colectomy+CRC patients"
	python "$PY_DIR/route_colectomy_crc.py" \
		--colectomy-dirs "$RESULTS/nonIBD_colectomy_rerun/gemma4-31B-thinking/rep3" \
			"$RESULTS/nonIBD_colectomy/gemma4-26-A4-nonThinking/rep1" \
			"$RESULTS/nonIBD_colectomy/qwen3.6-35-A3-nonThinking/rep2" \
		--crc-dirs "$RESULTS/nonIBD_crc_free_text_rerun/gemma4-31B-thinking/rep3" \
			"$RESULTS/nonIBD_crc_free_text/gemma4-26-A4-nonThinking/rep1" \
			"$RESULTS/nonIBD_crc_free_text/qwen3.6-35-A3-nonThinking/rep2" \
		--buckets "$NONIBD_BUCKETS" \
		--out-dir "$NONIBD_CRC_COL_IN" \
		&& touch "$NONIBD_CRC_COL_IN/.built" \
		&& log "NON-IBD colectomy_crc: inputs built"
) 9>"$INPUTS/.NONIBD_colectomy_crc.lock"
fi



>>>>>>> vinci_repo/master
