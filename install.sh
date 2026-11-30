#!/bin/bash
# ==========================================================
# 🚀 UNLIMITED DOWNLOADER — NOOB-PROOF INSTALLER (v4)
# ==========================================================

# System ko bolo ki koi sawaal na pooche (Auto-Yes)
export DEBIAN_FRONTEND=noninteractive

# Colors
C="\e[1;36m"; G="\e[1;32m"; R="\e[1;31m"; Y="\e[1;33m"; W="\e[1;37m"; N="\e[0m"

# Check if running in Termux
if [ -z "$PREFIX" ] || [[ "$PREFIX" != *"com.termux"* ]]; then
    echo -e "${R}❌ Ye script sirf Termux app ke liye hai.${N}"
    exit 1
fi

clear
echo -e "${C}╔════════════════════════════════════════════════╗${N}"
echo -e "${C}║ ${G}🚀 UNLIMITED DOWNLOADER - NOOB PROOF SETUP${C}     ║${N}"
echo -e "${C}╚════════════════════════════════════════════════╝${N}"

# ==========================================
# STEP 1: AUTO-REPAIR TERMUX
# ==========================================
echo -e "\n${Y}[1/5] 🔧 Termux System Check & Repair...${N}"
if ! curl -s https://google.com > /dev/null 2>&1; then
    echo -e "${Y}⚠️  System outdated/error detected. Auto-fixing...${N}"
    apt update -y && apt full-upgrade -y
    apt install curl -y --reinstall
fi

# ==========================================
# STEP 2: STORAGE PERMISSION
# ==========================================
echo -e "\n${Y}[2/5] 📁 Storage Permission Check...${N}"
if [ ! -d "/sdcard" ] || [ ! -w "/sdcard" ]; then
    echo -e "${W}👉 Screen par popup aayega, usme ${G}ALLOW${W} dabana!${N}"
    termux-setup-storage
    sleep 4
    TRIES=0
    while [ ! -w "/sdcard" ] && [ $TRIES -lt 3 ]; do
        echo -e "${R}❌ Permission nahi mili. Dobara ALLOW karo...${N}"
        termux-setup-storage
        sleep 4
        TRIES=$((TRIES+1))
    done
    if [ ! -w "/sdcard" ]; then
        echo -e "${R}❌ Storage permission ke bina download nahi hoga. Script stop.${N}"
        exit 1
    fi
fi

DL_DIR="/sdcard/Download/Unlimited"
mkdir -p "$DL_DIR"

# ==========================================
# STEP 3: INSTALL PACKAGES (FIXED)
# ==========================================
echo -e "\n${Y}[3/5] 📦 Installing required tools...${N}"
echo -e "${W}Python, FFmpeg, Aria2, Git install ho rahe hain...${N}"
apt install -y python ffmpeg aria2 git > /dev/null 2>&1 || {
    echo -e "${R}❌ Package install fail ho gaya. Internet check karo.${N}"; exit 1;
}

echo -e "${W}yt-dlp aur gallery-dl install ho rahe hain...${N}"
# FIX: Removed 'pip install --upgrade pip' to avoid termux error
python -m pip install --upgrade yt-dlp gallery-dl -q || {
    echo -e "${R}❌ pip install fail. Internet check karo.${N}"; exit 1;
}

for t in yt-dlp gallery-dl aria2c ffmpeg; do
    if ! command -v "$t" >/dev/null; then
        echo -e "${R}❌ Tool missing: $t. Kuch gadbad hai.${N}"; exit 1;
    fi
done

# ==========================================
# STEP 4: CONFIG & SHORTCUTS SETUP (FIXED)
# ==========================================
echo -e "\n${Y}[4/5] ⚙️ Setting up shortcuts & configs...${N}"

CONF="$HOME/.unlimitedrc"
cat > "$CONF" <<EOF
export DL_DIR="$DL_DIR"
export ARIA_OPTS="-x16 -s16 -k1M --file-allocation=none --continue=true --max-tries=5 --retry-wait=2 --content-disposition --auto-file-renaming --disk-cache=32M --summary-interval=1 --seed-time=0"
export YT_OPTS="--no-mtime --no-playlist --retries 10 --fragment-retries 10 --socket-timeout 15"
export YT_DL="--downloader aria2c --downloader-args aria2c:-x16 -s16 -k1M --file-allocation=none --disk-cache=32M"
EOF

FUNCS="$HOME/.unlimited.functions"
cat > "$FUNCS" <<'EOF'
# 📌 gdl "url" -> Pinterest (FIXED: removed --jobs and --)
gdl() {
    [ -z "$1" ] && { echo "📌 Usage: gdl \"<url>\""; return 1; }
    mkdir -p "$DL_DIR/Pinterest"
    echo "📌 Downloading Pinterest..."
    gallery-dl -d "$DL_DIR/Pinterest" --download-archive "$HOME/.gdl_archive.sqlite3" "$@"
}

# 🌐 idm "url" -> Universal Auto
idm() {
    [ -z "$1" ] && { echo "🌐 Usage: idm \"<url>\""; return 1; }
    local url="$1"
    case "$url" in
        magnet:*|*.torrent)
            mkdir -p "$DL_DIR/Torrent"
            echo "🧲 Torrent Downloading..."
            aria2c $ARIA_OPTS -d "$DL_DIR/Torrent" -- "$url" ;;
        *pinterest.*|*pin.it*|*pin.in*)
            gdl "$url" ;;
        *youtube.com*|*youtu.be*|*instagram.com*|*facebook.com*|*fb.watch*|*twitter.com*|*x.com*|*tiktok.com*|*reddit.com*|*vimeo.com*)
            vid "$url" ;;
        *)
            mkdir -p "$DL_DIR/Misc"
            echo "🌐 Universal Downloading..."
            if yt-dlp $YT_OPTS $YT_DL -o "$DL_DIR/Misc/%(title).100s [%(id)s].%(ext)s" -- "$url" 2>/dev/null; then
                return 0
            fi
            echo "🌐 Trying Direct Download..."
            aria2c $ARIA_OPTS -d "$DL_DIR/Misc" -- "$url" ;;
    esac
}

# 🎬 vid "url" -> Video
vid() {
    [ -z "$1" ] && { echo "🎬 Usage: vid \"<url>\""; return 1; }
    mkdir -p "$DL_DIR/Video"
    echo "🎬 Video Downloading..."
    yt-dlp $YT_OPTS $YT_DL -f "bv*+ba/b" --merge-output-format mp4 -o "$DL_DIR/Video/%(title).100s [%(id)s].%(ext)s" -- "$1"
}

# 🎵 mp3 "url" -> Audio
mp3() {
    [ -z "$1" ] && { echo "🎵 Usage: mp3 \"<url>\""; return 1; }
    mkdir -p "$DL_DIR/Audio"
    echo "🎵 Audio Downloading..."
    yt-dlp $YT_OPTS $YT_DL -x --audio-format mp3 --audio-quality 0 -o "$DL_DIR/Audio/%(title).100s [%(id)s].%(ext)s" -- "$1"
}

tdl() { [ -z "$1" ] && return 1; mkdir -p "$DL_DIR/Torrent"; aria2c $ARIA_OPTS -d "$DL_DIR/Torrent" -- "$1"; }
ddl() { [ -z "$1" ] && return 1; mkdir -p "$DL_DIR/Misc"; aria2c $ARIA_OPTS -d "$DL_DIR/Misc" -- "$1"; }
udl() { idm "$1"; }
udopen() { cd "$DL_DIR" && ls -lt | head -30; }
udupgrade() { python -m pip install --upgrade -q yt-dlp gallery-dl && echo "✅ Updated."; }
EOF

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
# STEP 5: SUCCESS MESSAGE & AUTO-RESTART
# ==========================================
echo -e "\n${Y}[5/5] 🎉 SETUP COMPLETE!${N}"
echo -e "${C}════════════════════════════════════════════════${N}"
echo -e "${G}✅ Sab kuch ready hai!${N}"
echo -e "${C}────────────────────────────────────────────────${N}"
echo -e "${W}Commands:${N}"
echo -e "  ${Y}idm \"url\"${N}  → Kisi bhi link ke liye"
echo -e "  ${Y}gdl \"url\"${N}  → Pinterest images"
echo -e "  ${Y}vid \"url\"${N}  → Video (Max Quality)"
echo -e "  ${Y}mp3 \"url\"${N}  → Audio MP3"
echo -e "  ${Y}tdl \"url\"${N}  → Torrent / Magnet"
echo -e "  ${Y}ddl \"url\"${N}  → Direct File"
echo -e "  ${Y}udopen${N}     → Downloads folder check karo"
echo -e "${C}────────────────────────────────────────────────${N}"
echo -e "${M}📲 Share Feature:${N} Kisi bhi app se link share karo → Termux → Auto download!"

# Agar command line se link pass kiya hai to seedha download karo
if [ -n "$1" ]; then
    source "$CONF"
    source "$FUNCS"
    idm "$1"
    echo ""
    read -p "Press Enter to exit..."
else
    # 👇 NOOB-PROOF FEATURE: Auto Restart Terminal 👇
    echo -e "\n${G}🔄 Auto-restarting terminal in 2 seconds...${N}"
    sleep 2
    exec bash
fi
