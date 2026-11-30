#!/bin/bash
# ==========================================================
# 🚀 IDM-TERMUX — ULTIMATE NOOB-PROOF INSTALLER (v10)
# ==========================================================

# Force non-interactive mode
export DEBIAN_FRONTEND=noninteractive

# Colors
C="\e[1;36m"; G="\e[1;32m"; R="\e[1;31m"; Y="\e[1;33m"; W="\e[1;37m"; M="\e[1;35m"; N="\e[0m"

# Check if running in Termux
if [ -z "$PREFIX" ] || [[ "$PREFIX" != *"com.termux"* ]]; then
    echo -e "${R}❌ This script is only for Termux.${N}"
    exit 1
fi

clear
echo -e "${C}╔════════════════════════════════════════════════╗${N}"
echo -e "${C}║ ${G}🚀 IDM-TERMUX - ULTIMATE SETUP${C}                  ║${N}"
echo -e "${C}║ ${W}👨‍💻 Author: Ahmed${C}                                ║${N}"
echo -e "${C}║ ${M}📢 Telegram: @nothingmodyowner${C}                   ║${N}"
echo -e "${C}╚════════════════════════════════════════════════╝${N}"

# ==========================================
# STEP 1: SYSTEM UPDATE & REPAIR
# ==========================================
echo -e "\n${Y}[1/6] 🔄 Updating Termux system (Please wait)...${N}"
dpkg --configure -a > /dev/null 2>&1
apt --fix-broken install -y > /dev/null 2>&1
apt update -y && apt upgrade -y > /dev/null 2>&1

# ==========================================
# STEP 2: STORAGE PERMISSION
# ==========================================
echo -e "\n${Y}[2/6] 📁 Storage Permission Check...${N}"
if [ ! -d "/sdcard" ] || [ ! -w "/sdcard" ]; then
    echo -e "${W}👉 A popup will appear. Please tap ${G}ALLOW${W}.${N}"
    termux-setup-storage
    sleep 4
    TRIES=0
    while [ ! -w "/sdcard" ] && [ $TRIES -lt 3 ]; do
        echo -e "${R}❌ Permission not granted. Please ALLOW again...${N}"
        termux-setup-storage
        sleep 4
        TRIES=$((TRIES+1))
    done
    if [ ! -w "/sdcard" ]; then
        echo -e "${R}❌ Storage permission is required. Script stopped.${N}"
        exit 1
    fi
fi

DL_DIR="/sdcard/Download/Unlimited"
mkdir -p "$DL_DIR"

# ==========================================
# STEP 3: INSTALL CORE PACKAGES
# ==========================================
echo -e "\n${Y}[3/6] 📦 Installing required tools...${N}"
echo -e "${W}Installing Python, FFmpeg, Aria2, Curl...${N}"
apt install -y python ffmpeg aria2 git curl || {
    echo -e "${R}❌ Package installation failed.${N}"; exit 1;
}

echo -e "${W}Installing yt-dlp and gallery-dl...${N}"
python -m pip install --upgrade yt-dlp gallery-dl -q || {
    echo -e "${R}❌ pip install failed. Check internet.${N}"; exit 1;
}

for t in yt-dlp gallery-dl aria2c ffmpeg; do
    if ! command -v "$t" >/dev/null; then
        echo -e "${R}❌ Tool missing: $t.${N}"; exit 1;
    fi
done

# ==========================================
# STEP 4: CONFIG & SHORTCUTS (BEST LOGIC)
# ==========================================
echo -e "\n${Y}[4/6] ⚙️ Setting up shortcuts & configs...${N}"

CONF="$HOME/.unlimitedrc"
cat > "$CONF" <<EOF
export DL_DIR="$DL_DIR"
# Bash Arrays for Perfect Argument Handling
ARIA_OPTS=(-x16 -s16 -k1M --file-allocation=none --continue=true --max-tries=5 --retry-wait=2 --content-disposition --auto-file-renaming --disk-cache=32M --summary-interval=1 --seed-time=0)
YT_OPTS=(--no-mtime --no-playlist --retries 10 --fragment-retries 10 --socket-timeout 15 --restrict-filenames)
YT_DL=(--downloader aria2c --downloader-args "aria2c:-x16 -s16 -k1M --file-allocation=none --disk-cache=32M")
export ARIA_OPTS YT_OPTS YT_DL
EOF

FUNCS="$HOME/.unlimited.functions"
cat > "$FUNCS" <<'EOF'
# 📌 gdl "url" -> Pinterest
gdl() {
    [ -z "$1" ] && { echo "📌 Usage: gdl \"<url>\""; return 1; }
    mkdir -p "$DL_DIR/Pinterest"
    echo "📌 Downloading Pinterest images..."
    gallery-dl -d "$DL_DIR/Pinterest" --download-archive "$HOME/.gdl_archive.sqlite3" -- "$@"
}

# 🌐 idm "url" -> Universal Smart Auto-Detect
idm() {
    [ -z "$1" ] && { echo "🌐 Usage: idm \"<url>\""; return 1; }
    local url="$1"
    case "$url" in
        magnet:*|*.torrent)
            mkdir -p "$DL_DIR/Torrent"
            echo "🧲 Downloading Torrent..."
            aria2c "${ARIA_OPTS[@]}" -d "$DL_DIR/Torrent" -- "$url" ;;
        *pinterest.*|*pin.it*|*pin.in*)
            gdl "$url" ;;
        *youtube.com*|*youtu.be*|*instagram.com*|*facebook.com*|*fb.watch*|*twitter.com*|*x.com*|*tiktok.com*|*reddit.com*|*vimeo.com*)
            vid "$url" ;;
        *)
            mkdir -p "$DL_DIR/Misc"
            echo "🌐 Universal Link Detected. Trying yt-dlp..."
            if yt-dlp "${YT_OPTS[@]}" "${YT_DL[@]}" -o "$DL_DIR/Misc/%(title).100s [%(id)s].%(ext)s" -- "$url"; then
                return 0
            fi
            echo "🌐 yt-dlp failed. Trying Direct Download via aria2c..."
            aria2c "${ARIA_OPTS[@]}" -d "$DL_DIR/Misc" -- "$url" ;;
    esac
}

# 🎬 vid "url" -> Video (Max Quality)
vid() {
    [ -z "$1" ] && { echo "🎬 Usage: vid \"<url>\""; return 1; }
    mkdir -p "$DL_DIR/Video"
    echo "🎬 Downloading Video (Max Quality via aria2c)..."
    yt-dlp "${YT_OPTS[@]}" "${YT_DL[@]}" -f "bv*+ba/b" --merge-output-format mp4 -o "$DL_DIR/Video/%(title).100s [%(id)s].%(ext)s" -- "$1"
}

# 🎵 mp3 "url" -> Audio (High Quality)
mp3() {
    [ -z "$1" ] && { echo "🎵 Usage: mp3 \"<url>\""; return 1; }
    mkdir -p "$DL_DIR/Audio"
    echo "🎵 Downloading Audio (MP3)..."
    yt-dlp "${YT_OPTS[@]}" "${YT_DL[@]}" -x --audio-format mp3 --audio-quality 0 -o "$DL_DIR/Audio/%(title).100s [%(id)s].%(ext)s" -- "$1"
}

# 🧲 tdl "url" -> Torrent only
tdl() { [ -z "$1" ] && return 1; mkdir -p "$DL_DIR/Torrent"; aria2c "${ARIA_OPTS[@]}" -d "$DL_DIR/Torrent" -- "$1"; }

# 🔗 ddl "url" -> Direct HTTP File
ddl() { [ -z "$1" ] && return 1; mkdir -p "$DL_DIR/Misc"; aria2c "${ARIA_OPTS[@]}" -d "$DL_DIR/Misc" -- "$1"; }

# 🚀 udl -> Alias for idm
udl() { idm "$1"; }

# 📂 udopen -> Open latest files
udopen() { cd "$DL_DIR" && ls -lt | head -30; }

# 🆙 udupgrade -> Update downloaders
udupgrade() { python -m pip install --upgrade -q yt-dlp gallery-dl && echo "✅ Updated successfully."; }
EOF

# ==========================================
# STEP 5: BASHRC & SHARE FEATURE
# ==========================================
echo -e "\n${Y}[5/6] 🔗 Configuring .bashrc & Share feature...${N}"

BASHRC="$HOME/.bashrc"
cp "$BASHRC" "$BASHRC.bak.$(date +%s)" 2>/dev/null
sed -i '/# >>> unlimited-downloader >>>/,/# <<< unlimited-downloader <<</d' "$BASHRC" 2>/dev/null
cat >> "$BASHRC" <<EOF

# >>> unlimited-downloader >>>
[ -f "\$HOME/.unlimitedrc" ] && source "\$HOME/.unlimitedrc"
[ -f "\$HOME/.unlimited.functions" ] && source "\$HOME/.unlimited.functions"
# <<< unlimited-downloader <<<
EOF

mkdir -p "$HOME/.termux"
OPENER="$HOME/.termux/termux-url-opener"
cat > "$OPENER" <<'EOF'
#!/bin/bash
source "$HOME/.unlimitedrc" 2>/dev/null
source "$HOME/.unlimited.functions" 2>/dev/null
idm "$1"
echo ""
read -p "Press Enter to exit..."
EOF
chmod +x "$OPENER"

# ==========================================
# STEP 6: SUCCESS MESSAGE & AUTO-RESTART
# ==========================================
echo -e "\n${Y}[6/6] 🎉 SETUP COMPLETE!${N}"
echo -e "${C}════════════════════════════════════════════════${N}"
echo -e "${G}✅ Everything is ready!${N}"
echo -e "${C}────────────────────────────────────────────────${N}"
echo -e "${W}Available Commands:${N}"
echo -e "  ${Y}idm \"url\"${N}  → Universal downloader (Any link)"
echo -e "  ${Y}gdl \"url\"${N}  → Pinterest images"
echo -e "  ${Y}vid \"url\"${N}  → Video (Max Quality)"
echo -e "  ${Y}mp3 \"url\"${N}  → Audio MP3"
echo -e "  ${Y}tdl \"url\"${N}  → Torrent / Magnet"
echo -e "  ${Y}ddl \"url\"${N}  → Direct File"
echo -e "  ${Y}udopen${N}     → Open Downloads folder"
echo -e "  ${Y}udupgrade${N}  → Update tools"
echo -e "${C}────────────────────────────────────────────────${N}"
echo -e "${M}📲 Share Feature:${N} Share a link from any app to Termux for auto-download!"
echo -e "${C}════════════════════════════════════════════════${N}"
echo -e "${G}❤️  Script by Ahmed | TG: @nothingmodyowner${N}"
echo -e "${C}════════════════════════════════════════════════${N}"

if [ -n "$1" ]; then
    source "$CONF"
    source "$FUNCS"
    idm "$1"
    echo ""
    read -p "Press Enter to exit..."
else
    echo -e "\n${G}🔄 Auto-restarting terminal in 2 seconds...${N}"
    sleep 2
    exec bash
fi
