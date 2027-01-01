# Bagian root. Dibungkus writeShellApplication (hotspot.nix), jadi
# shebang, set -euo pipefail, dan PATH (iw, create_ap, dll) sudah diurus Nix.
PID_FILE="/run/quickshell-hotspot.pid"
LOG_FILE="/run/quickshell-hotspot.log"

ap_up() {
    # Pakai variabel, bukan pipe ke grep -q, supaya aman dari SIGPIPE + pipefail
    local out
    out="$(iw dev 2>/dev/null || true)"
    [[ "$out" == *"type AP"* ]]
}

wait_for() {
    # wait_for up|down <jumlah-iterasi-0.5s>
    local want="$1" tries="$2" i
    for ((i = 0; i < tries; i++)); do
        if [[ "$want" == "up" ]] && ap_up; then return 0; fi
        if [[ "$want" == "down" ]] && ! ap_up; then return 0; fi
        sleep 0.5
    done
    return 1
}

# Frekuensi (MHz) koneksi Wi-Fi yang sedang aktif di interface ini, kosong kalau belum tersambung
sta_freq() {
    iw dev "$1" link 2>/dev/null | awk '/freq:/ {print int($2); exit}' || true
}

# Set regdomain ke ID hanya kalau belum (tanpa churn kalau sudah benar).
# Tanpa ini channel 5 GHz ditandai no-IR dan AP tidak bisa transmit.
ensure_reg_id() {
    local reg
    reg="$(iw reg get 2>/dev/null || true)"
    if [[ "$reg" != *"country ID"* ]]; then
        iw reg set ID || true
        sleep 1
    fi
}

# Chip harus bisa AP + client bersamaan (mode 1 interface)
check_concurrent() {
    local combos
    combos="$(iw list 2>/dev/null | grep -E '#\{' || true)"
    if ! grep -qE 'managed.*AP|AP.*managed' <<<"$combos"; then
        echo "Chip Wi-Fi ini tidak support AP + client bersamaan. Pakai adapter kedua (mis. USB Wi-Fi)." >&2
        return 1
    fi
}

case "${1:-}" in
    start)
        ap="${2:?missing ap_iface}"
        inet="${3:?missing inet_iface}"
        ssid="${4:?missing ssid}"
        pw="${5:?missing password}"
        band="${6:-5}"
        chan="${7:-149}"
        hidden="${8:-0}"
        isolate="${9:-0}"
        share_mode="${10:-nat}"

        args=(--daemon --pidfile "$PID_FILE" --logfile "$LOG_FILE" --ieee80211n)
        if [[ "$hidden" == "1" ]]; then
            args+=(--hidden)
        fi
        if [[ "$isolate" == "1" ]]; then
            args+=(--isolate-clients)
        fi
        if [[ "$share_mode" == "none" ]]; then
            args+=(-n)
        fi
        freq=""

        if [[ "$share_mode" != "none" && "$ap" == "$inet" ]]; then
            check_concurrent || exit 1
            freq="$(sta_freq "$ap")"
        fi

        if [[ -n "$freq" ]]; then
            # 1 interface + Wi-Fi tersambung: AP WAJIB di channel yang sama dengan koneksi.
            # Channel harus dikasih eksplisit: kalau cuma --freq-band, create_ap lompat ke
            # channel default (36) dan gagal.
            ensure_reg_id
            if ((freq >= 5000)); then
                args+=(--freq-band 5 -c "$(((freq - 5000) / 5))")
            else
                args+=(-c "$(((freq - 2407) / 5))")
            fi
        else
            # 2 interface, atau 1 interface tapi belum tersambung: AP berdiri sendiri
            ensure_reg_id
            if [[ "$band" == "5" ]]; then
                args+=(--freq-band 5 -c "$chan")
            else
                args+=(-c "$chan")
            fi
        fi

        iw dev "$ap" set power_save off 2>/dev/null || true

        # Bersihkan instance lama biar tidak numpuk
        create_ap --stop "$ap" >/dev/null 2>&1 || true
        rm -f "$PID_FILE" "$LOG_FILE"

        if [[ "$share_mode" == "none" ]]; then
            create_ap "${args[@]}" "$ap" "$ssid" "$pw" >/dev/null 2>&1 || true
        else
            create_ap "${args[@]}" "$ap" "$inet" "$ssid" "$pw" >/dev/null 2>&1 || true
        fi

        # --daemon langsung return sebelum AP naik: tunggu sampai ada interface type AP,
        # lalu pastikan dia bertahan beberapa detik (kalau mati cepat, laporkan sebagai gagal).
        if wait_for up 30; then
            sleep 3
            if ap_up; then
                exit 0
            fi
        fi
        tail_log="$(tail -n 5 "$LOG_FILE" 2>/dev/null | tr '\n' ' ' || true)"
        create_ap --stop "$ap" >/dev/null 2>&1 || true
        echo "Hotspot gagal naik/mati sendiri. ${tail_log}" >&2
        exit 1
        ;;
    stop)
        ap="${2:-}"
        if [[ -n "$ap" ]]; then
            create_ap --stop "$ap" >/dev/null 2>&1 || true
        fi
        if ! wait_for down 6; then
            if [[ -f "$PID_FILE" ]]; then
                pid="$(cat "$PID_FILE" 2>/dev/null || true)"
                if [[ -n "$pid" ]]; then
                    kill -TERM "$pid" 2>/dev/null || true
                fi
            fi
            if ! wait_for down 6; then
                # Cmdline script ini sendiri tidak mengandung "create_ap", jadi aman
                pkill -TERM -f 'create_ap' 2>/dev/null || true
                wait_for down 6 || true
            fi
        fi
        rm -f "$PID_FILE"
        if ap_up; then
            echo "Hotspot masih aktif setelah stop" >&2
            exit 1
        fi
        ;;
    *)
        echo "Usage: quickshell-hotspot-root {start <ap> <inet> <ssid> <pw> <band> <ch>|stop [ap]}" >&2
        exit 2
        ;;
esac
