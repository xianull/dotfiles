#!/bin/bash
# Synced lyrics for the playing track.
#
#   get_lyrics.sh dump TITLE ARTIST [APP]  →  TSV "seconds<TAB>text" or MISS
#                                      （给了 APP 就读时长，艺人名对不上时按歌名 + 时长再找一次）
#   get_lyrics.sh pos APP            →  player position seconds, or EMPTY
#   get_lyrics.sh APP TITLE ARTIST   →  current line (legacy)
#
# Timed LRC is fetched once per track (lrclib, then NetEase) and parsed
# into a sidecar .idx. The hot path is only an AppleScript position query.

CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/sketchybar"
LYRIC_DIR="$CACHE/lyrics"
MISS_TTL=21600

run_to() {
  local secs=$1
  shift
  perl -e '
    my $secs = shift;
    my $pid = fork();
    exit 127 unless defined $pid;
    if ($pid == 0) { exec @ARGV; exit 127; }
    $SIG{ALRM} = sub {
      kill "TERM", $pid;
      select undef, undef, undef, 0.2;
      kill "KILL", $pid;
      exit 124;
    };
    alarm $secs;
    waitpid $pid, 0;
    alarm 0;
    exit($? >> 8);
  ' "$secs" "$@"
}

get_pos() {
  local app="$1"
  case "$app" in
    Music)
      run_to 2 osascript -e 'tell application "Music" to if it is running then player position' 2>/dev/null
      ;;
    Spotify)
      run_to 2 osascript -e 'tell application "Spotify" to if it is running then player position' 2>/dev/null
      ;;
    *)
      ;;
  esac
}

# 曲长（秒），读不到就空
get_duration() {
  case "$1" in
    Music)
      run_to 2 osascript -e 'tell application "Music" to if it is running then duration of current track' 2>/dev/null
      ;;
    Spotify)
      run_to 2 osascript -e 'tell application "Spotify" to if it is running then (duration of current track) / 1000' 2>/dev/null
      ;;
  esac
}

track_key() {
  printf '%s' "$1|$2" | /usr/bin/shasum -a 256 | awk '{print $1}'
}

# 0 saved, 1 no usable lyrics, 2 another fetch already running
fetch_lrc() {
  local title="$1" artist="$2" lrc="$3" key="$4"
  local lockdir="$LYRIC_DIR/$key.lockdir"
  # 抓取进程被杀（重启 bar / 关机）会留下锁目录；超过 2 分钟的一定是死锁
  [ -n "$(find "$lockdir" -maxdepth 0 -mmin +2 2>/dev/null)" ] && rmdir "$lockdir" 2>/dev/null
  if ! mkdir "$lockdir" 2>/dev/null; then
    return 2
  fi
  TITLE="$title" ARTIST="$artist" OUT="$lrc" DURATION="${DURATION:-}" python3 - <<'PY'
import json, os, re, subprocess, sys, urllib.error, urllib.parse, urllib.request

title = os.environ.get("TITLE") or ""
artist = os.environ.get("ARTIST") or ""
out = os.environ.get("OUT") or ""

def get(url, data=None, headers=None, timeout=6):
    h = {"User-Agent": "Mozilla/5.0", "Referer": "https://music.163.com"}
    if headers:
        h.update(headers)
    req = urllib.request.Request(url, data=data, headers=h)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()

def timed_enough(lrc):
    return len(re.findall(r"\[\d+:\d+", lrc or "")) >= 3

def save(lrc):
    if not timed_enough(lrc):
        return False
    with open(out, "w", encoding="utf-8") as f:
        f.write(lrc)
    return True

ua = {"User-Agent": "sketchybar-lyrics/1.0"}

def convert(texts, transform):
    # 简繁转换走 macOS 自带的 ICU（JXA），不额外装库；失败就原样返回
    js = 'ObjC.import("Foundation");ObjC.unwrap($(%s).stringByApplyingTransformReverse("%s",false))'
    try:
        r = subprocess.run(
            ["osascript", "-l", "JavaScript", "-e", js % (json.dumps("\n".join(texts)), transform)],
            capture_output=True, text=True, timeout=4,
        )
        got = r.stdout.rstrip("\n").split("\n")
        return got if r.returncode == 0 and len(got) == len(texts) else texts
    except Exception:
        return texts

def norm(x):
    return re.sub(r"[\W_]+", "", x or "").lower()

want_t = norm(convert([title], "Hant-Hans")[0])

def same_title(name):
    # 搜索是按"艺人 歌名"全文匹配的，专辑名撞上也会返回（愿与愁 → 同专辑的《醉赤壁》），必须自己核对歌名。
    # 两边都转成简体再比，lrclib 常把歌名存成繁体
    n = norm(name)
    return bool(want_t and n and (want_t in n or n in want_t))

# 网络出错 / 被限流不算"没有这首歌"：退出码 3，调用方不写 .miss，下次还会再试
unclean = False

try:
    q = urllib.parse.urlencode({"track_name": title, "artist_name": artist})
    data = json.loads(get("https://lrclib.net/api/get?" + q, headers=ua))
    if save(data.get("syncedLyrics") or ""):
        sys.exit(0)
except urllib.error.HTTPError as e:
    unclean = unclean or e.code != 404
except Exception:
    unclean = True

try:
    hant = convert([title], "Hans-Hant")[0]
    for t in dict.fromkeys([title, hant]):
        q = urllib.parse.urlencode({"q": f"{artist} {t}".strip()})
        arr = json.loads(get("https://lrclib.net/api/search?" + q, headers=ua)) or []
        names = convert([r.get("trackName") or "" for r in arr], "Hant-Hans") if arr else []
        for row, name in zip(arr, names):
            if same_title(name) and save(row.get("syncedLyrics") or ""):
                sys.exit(0)
except Exception:
    unclean = True

# 艺人名对不上（本名 / 艺名 / feat. 写法不同，比如 Abel Tesfaye ≠ The Weeknd）：只按歌名搜，
# 再用曲长核对（±2s）；同名歌很多，不核对时长会拿错。网易云常被限流，这一步放在它前面
dur = float(os.environ.get("DURATION") or 0)
if dur > 0:
    try:
        q = urllib.parse.urlencode({"track_name": title})
        arr = json.loads(get("https://lrclib.net/api/search?" + q, headers=ua)) or []
        names = convert([r.get("trackName") or "" for r in arr], "Hant-Hans") if arr else []
        for row, name in zip(arr, names):
            if same_title(name) and abs((row.get("duration") or 0) - dur) <= 2 and save(row.get("syncedLyrics") or ""):
                sys.exit(0)
    except Exception:
        unclean = True

try:
    body = urllib.parse.urlencode(
        {"s": f"{artist} {title}".strip(), "type": 1, "limit": 5, "offset": 0}
    ).encode()
    data = json.loads(get("https://music.163.com/api/cloudsearch/pc", data=body))
    if data.get("code") != 200:
        unclean = True  # -462 = 要验证码，被限流了
    songs = (data.get("result") or {}).get("songs") or []
    want_a = artist.strip().lower()

    def score(song):
        arts = ",".join((a.get("name") or "") for a in (song.get("ar") or [])).lower()
        return 3 if want_a and want_a in arts else 0

    songs = sorted(songs, key=score, reverse=True)
    names = convert([x.get("name") or "" for x in songs], "Hant-Hans") if songs else []
    for song, name in zip(songs, names):
        sid = song.get("id")
        if not sid or not same_title(name):
            continue
        lyr = json.loads(get(f"https://music.163.com/api/song/lyric?id={sid}&lv=1&kv=1&tv=1"))
        lrc = ((lyr.get("lrc") or {}).get("lyric") or "")
        if save(lrc):
            sys.exit(0)
except Exception:
    unclean = True

sys.exit(3 if unclean else 1)
PY
  local rc=$?
  rmdir "$lockdir" 2>/dev/null || true
  return $rc
}

build_idx() {
  local lrc="$1" idx="$2"
  LRC="$lrc" IDX="$idx" python3 - <<'PY'
import os, re, sys

path = os.environ.get("LRC") or ""
idx_path = os.environ.get("IDX") or ""
credit = re.compile(
    r"^(作词|作曲|编曲|制作|录音|混音|出品|词\s*[:：]|曲\s*[:：]|编\s*[:：])"
)

rows = []
with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        times = re.findall(r"\[(\d+):(\d+(?:\.\d+)?)\]", line)
        text = re.sub(r"\[\d+:\d+(?:\.\d+)?\]", "", line)
        text = re.sub(r"<\d+:\d+(?:\.\d+)?>", "", text)
        text = re.sub(r"\s+", " ", text).strip()
        text = re.sub(r"^['\"]|['\"]$", "", text).strip()
        if not text or credit.match(text):
            continue
        for m, s in times:
            t = int(m) * 60 + float(s)
            # 开头的"录音工程师 : 某某"之类署名行，不是歌词
            if t < 30 and re.match(r"^[^:：]{1,16}\s*[:：]\s*\S", text):
                continue
            rows.append((t, text))

if not rows:
    sys.exit(1)

rows.sort()
with open(idx_path, "w", encoding="utf-8") as out:
    for when, text in rows:
        text = text.replace("\t", " ").replace("\n", " ")
        out.write(f"{when:.3f}\t{text}\n")
PY
}

miss_fresh() {
  local miss="$1"
  [ -f "$miss" ] || return 1
  local age
  age=$(($(date +%s) - $(stat -f %m "$miss" 2>/dev/null || echo 0)))
  [ "$age" -ge 0 ] && [ "$age" -lt "$MISS_TTL" ]
}

ensure_idx() {
  local title="$1" artist="$2"
  mkdir -p "$LYRIC_DIR"
  local key lrc idx miss
  key=$(track_key "$title" "$artist")
  lrc="$LYRIC_DIR/$key.lrc"
  idx="$LYRIC_DIR/$key.idx"
  miss="$LYRIC_DIR/$key.miss"

  if [ ! -s "$lrc" ]; then
    if miss_fresh "$miss"; then
      return 1
    fi
    # 过期的"没有这首歌"标记顺手清掉（没人再播的歌，标记永远不会被覆盖）
    find "$LYRIC_DIR" -name '*.miss' -mmin +$((MISS_TTL / 60)) -delete 2>/dev/null
    fetch_lrc "$title" "$artist" "$lrc" "$key"
    local rc=$?
    if [ -s "$lrc" ]; then
      rm -f "$miss"
    elif [ "$rc" -eq 1 ]; then
      : >"$miss"
      return 1
    else
      return 2 # 别处正在抓 / 网络出错 / 被限流：不是"没有这首歌"，稍后再试
    fi
  fi

  if [ ! -s "$idx" ] || [ "$lrc" -nt "$idx" ]; then
    if ! build_idx "$lrc" "$idx"; then
      rm -f "$idx"
      return 1
    fi
  fi
  printf '%s' "$idx"
}

pick_legacy() {
  local pos="$1" idx="$2"
  POS="$pos" IDX="$idx" python3 - <<'PY'
import os
pos = float(os.environ.get("POS") or 0) + 0.12
cur = ""
with open(os.environ["IDX"], encoding="utf-8", errors="replace") as f:
    for line in f:
        line = line.rstrip("\n")
        if "\t" not in line:
            continue
        when_s, text = line.split("\t", 1)
        try:
            when = float(when_s)
        except ValueError:
            continue
        if when <= pos:
            cur = text
        else:
            break
print(cur if cur else "EMPTY")
PY
}

cmd="$1"
case "$cmd" in
  pos)
    pos=$(get_pos "$2" | tr -d '[:space:]')
    case "$pos" in
      ""|missing*|null|"?")
        echo EMPTY
        ;;
      *)
        echo "$pos"
        ;;
    esac
    ;;
  dump)
    title="$2"
    artist="$3"
    DURATION=$(get_duration "$4")
    if [ -z "$title" ] && [ -z "$artist" ]; then
      echo MISS
      exit 0
    fi
    idx=$(ensure_idx "$title" "$artist")
    case $? in
      0) cat "$idx" ;;
      2) echo BUSY ;;
      *) echo MISS ;;
    esac
    ;;
  *)
    app="$1"
    title="$2"
    artist="$3"
    if [ -z "$title" ] && [ -z "$artist" ]; then
      echo EMPTY
      exit 0
    fi
    idx=$(ensure_idx "$title" "$artist") || { echo EMPTY; exit 0; }
    pos=$(get_pos "$app" | tr -d '[:space:]')
    case "$pos" in
      ""|missing*|null|"?")
        echo EMPTY
        exit 0
        ;;
    esac
    pick_legacy "$pos" "$idx"
    ;;
esac
