# CPU使用率の内訳を「起動元」単位で集計し、1サンプル1行で出力し続ける。
#
# cc1plus だけ見ても何のビルドか分からないので、親をたどって nixos-rebuild の
# ような大元のコマンドにまとめ、実際に重いプロセスは詳細として添える。
#
# 出力(タブ区切り): 全体% \t I/O待ち% \t その他% [\t 起動元 \t % \t プロセス数 \t 詳細]...
#
# % は全コア合計を100とした値で、SystemStatsService.cpuPercent(=猫の速度)と
# 同じ尺度・同じ定義(idle以外すべて。iowaitも含む)に揃えている。
# 「その他」は上位に入らないものと、割り込み処理など起動元を特定できない分。

BEGIN {
    TOP = 5
    sample(0)
    system("sleep 0.4")      # 初回だけ短くして、ホバー後すぐ表示する
    while (1) {
        sample(1)
        system("sleep 1.5")
    }
}

function sample(emit,    cmd, line, n, f, i, pid, comm, t, total, idle, iowait,
                         dt, cur, reaped, gone, p, hops, delta, root, use, cnt, sub_, order, out, shown, rest, pct) {
    cmd = "cat /proc/stat /proc/[0-9]*/stat 2>/dev/null"
    while ((cmd | getline line) > 0) {
        if (line ~ /^cpu /) {
            n = split(line, f, " ")
            for (i = 2; i <= n; i++) total += f[i]
            idle = f[5]; iowait = f[6]
            continue
        }
        # comm は空白や括弧を含みうるので、最後の ")" で区切る
        if (!match(line, /^[0-9]+ \(.*\) /)) continue
        pid  = line + 0
        comm = substr(line, index(line, "(") + 1, RLENGTH - index(line, "(") - 2)
        split(substr(line, RLENGTH + 1), f, " ")
        t = f[12] + f[13]                       # utime + stime
        cur[pid] = t
        reaped[pid] = f[14] + f[15]             # cutime + cstime (回収済みの子の累計)
        # f[20]=starttime。PID再利用は別プロセスとして扱う。
        # 前回いなかったプロセスはサンプル間に生まれたので全量を数える
        start[pid] = f[20]
        delta[pid] = t - ((pid in prevT && prevStart[pid] == f[20]) ? prevT[pid] : 0)
        comms[pid] = comm
        ppid[pid]  = f[2]
    }
    close(cmd)

    dt = total - prevTotal
    if (emit && dt > 0) {
        for (pid in delta) {
            if (delta[pid] <= 0) continue
            root = appname(origin(pid))
            use[root] += delta[pid]
            cnt[root]++
            sub_[root][appname(pid)] += delta[pid]
        }

        # サンプル間に終了したプロセス(短命なコンパイラ等)の分は、親の cutime の
        # 増加に現れる。ただし前回までに数えた分も含むので、消えたプロセスの
        # 前回値を、生き残っている最も近い祖先から差し引く
        for (pid in prevT) {
            if (pid in cur && prevStart[pid] == start[pid]) continue
            hops = 0
            for (p = prevPpid[pid]; p in prevT && hops++ < 64; p = prevPpid[p])
                if (p in cur && prevStart[p] == start[p]) {
                    gone[p] += prevT[pid] + prevReaped[pid]
                    break
                }
        }
        for (pid in reaped) {
            t = reaped[pid] - gone[pid]
            if (pid in prevT && prevStart[pid] == start[pid]) t -= prevReaped[pid]
            if (t <= 0) continue
            root = appname(origin(pid))
            use[root] += t
            if (!(root in cnt)) cnt[root] = 1
            sub_[root][appname(pid) " の子"] += t
        }

        rest = dt - (idle - prevIdle) - (iowait - prevIowait)
        n = asorti(use, order, "@val_num_desc")
        for (i = 1; i <= n && shown < TOP; i++) {
            pct = use[order[i]] * 100 / dt
            if (pct < 0.1) break
            out = out sprintf("\t%s\t%.1f\t%d\t%s", order[i], pct, cnt[order[i]],
                                detail(order[i], sub_[order[i]], dt))
            rest -= use[order[i]]
            shown++
        }
        printf "%.1f\t%.1f\t%.1f%s\n", clamp((dt - (idle - prevIdle)) * 100 / dt),
               clamp((iowait - prevIowait) * 100 / dt), clamp(rest * 100 / dt), out
        # 読み手(quickshell)が終了していたら書き込みに失敗して抜ける
        fflush()
    }

    prevTotal = total; prevIdle = idle; prevIowait = iowait
    delete prevT; delete prevStart; delete prevReaped; delete prevPpid
    for (pid in cur) {
        prevT[pid] = cur[pid]; prevStart[pid] = start[pid]
        prevReaped[pid] = reaped[pid]; prevPpid[pid] = ppid[pid]
    }
    delete start; delete comms; delete ppid; delete argc; delete argv; delete names
}

function clamp(v) { return v < 0 ? 0 : (v > 100 ? 100 : v) }

# Nixストアのハッシュ(32文字)も落とす
function basename(p) { sub(/.*\//, "", p); sub(/^[0-9a-z]{32}-/, "", p); return p }

# 起動元の下で実際にCPUを使っているプロセス上位3つ。起動元自身だけなら空
function detail(root, procs, dt,    order, n, i, pct, out, k) {
    n = asorti(procs, order, "@val_num_desc")
    for (i = 1; i <= n && k < 3; i++) {
        pct = procs[order[i]] * 100 / dt
        if (pct < 0.5) break
        if (order[i] == root) continue
        out = out (out == "" ? "" : " · ") order[i] " " sprintf("%.0f%%", pct)
        k++
    }
    return out
}

# 親をたどり、対話シェルやセッション管理の手前にある最上位のプロセスを返す
function origin(pid,    p, top, hops) {
    top = pid
    # 配列のキーは文字列なので +0 しないと p > 2 が文字列比較になる
    for (p = pid + 0; p > 2 && (p in comms) && hops++ < 64; ) {
        if (is_boundary(p)) break
        if (!is_wrapper(p)) top = p
        # デーモン経由のビルドは依頼元の子孫にならない。接続ごとの nix-daemon は
        # 引数に依頼元のPIDを持つので、そこから先は依頼元をたどる
        if (comms[p] == "nix-daemon" && arg(p, 2) ~ /^[0-9]+$/ && (arg(p, 2) in comms))
            p = arg(p, 2) + 0
        else
            p = ppid[p]
    }
    return top
}

function is_shell(pid) { return comms[pid] ~ /^(bash|zsh|fish|sh|dash|nu)$/ }

# シェルが -c で動いているか(-lc のような結合形も含む)
function has_dash_c(pid,    i) {
    for (i = 2; i <= load_args(pid); i++) {
        if (argv[pid][i] ~ /^-[a-z]*c$/) return 1
        if (argv[pid][i] !~ /^-/) return 0
    }
    return 0
}

# ここより上は「何が原因か」の答えにならない、という境界
function is_boundary(pid,    i) {
    if (comms[pid] ~ /^(systemd|\.?Hyprland.*|start-hyprland|\.?quickshell.*|\.?alacritty.*|\.?kitty.*|foot|\.?ghostty.*|rex|tmux.*|login|sshd.*)$/)
        return 1
    if (!is_shell(pid)) return 0
    # スクリプトも -c も持たないシェル = 人が操作している端末
    for (i = 2; i <= load_args(pid); i++)
        if (argv[pid][i] !~ /^-/) return 0
    return !has_dash_c(pid)
}

# 別のコマンドを起動するだけで、名前を出しても意味がないもの
function is_wrapper(pid) {
    return comms[pid] ~ /^(sudo|doas|timeout|env|nice|ionice|setsid|nohup|time|xargs|systemd-inhibit)$/ ||
           (is_shell(pid) && has_dash_c(pid))
}

function arg(pid, i) { return i <= load_args(pid) ? argv[pid][i] : "" }

# 先頭の引数だけ読み、サンプル内で使い回す
function load_args(pid,    file, rs, n, a) {
    if (pid in argc) return argc[pid]
    file = "/proc/" pid "/cmdline"
    rs = RS; RS = "\0"
    while (n < 6 && (getline a < file) > 0) argv[pid][++n] = a
    close(file)
    RS = rs
    return argc[pid] = n + 0
}

# comm は15文字で切れる上、Firefoxの子は "Isolated Web Co" のような名前になる
# ので argv[0] を使う。インタプリタはスクリプト名で表す。
function appname(pid,    name, script, i, n) {
    if (pid in names) return names[pid]
    n = load_args(pid)
    name = arg(pid, 1)
    sub(/ .*/, "", name)                        # "/opt/x --type=..." 形式の対策
    sub(/^-/, "", name)                         # ログインシェル
    name = basename(name)
    if (name == "" || name == "exe" || name ~ /:$/) name = comms[pid]
    name = unwrap(name)

    if (name ~ /^(python[0-9.]*|node|bun|deno|ruby|perl|bash|sh|zsh)$/)
        for (i = 2; i <= n; i++)
            if (argv[pid][i] ~ (is_shell(pid) ? "^-[a-z]*c$" : "^-[a-z]*[cem]$"))
                break                           # インラインコードは名前にならない
            else if (argv[pid][i] != "" && argv[pid][i] !~ /^-/) {
                script = unwrap(basename(argv[pid][i]))
                # main.py のような名前は単独では分かりにくいので言語名を残す
                name = script ~ /\./ ? name " " script : script
                break
            }
    gsub(/[\t\n\r]/, " ", name)
    return names[pid] = substr(name, 1, 40)
}

# Nix の wrapper 名 ".foo-wrapped" を "foo" に戻す(comm では途中で切れている)
function unwrap(name) {
    if (name ~ /^\..*-w[a-z]*$/) { sub(/^\./, "", name); sub(/-w[a-z]*$/, "", name) }
    return name
}
