#!/bin/bash
# 安装 Link 的 LaunchAgent 定时任务到 ~/Library/LaunchAgents/
# 用法: bash ~/link/scripts/install-launchagents.sh

set -euo pipefail

LINK_DIR="$HOME/link"
SCRIPTS="$LINK_DIR/scripts"
LA_DIR="$HOME/Library/LaunchAgents"
mkdir -p "$LA_DIR"

# ---- 每日兜底扫描 23:00 ----
cat > "$LA_DIR/com.link.daily-scan.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.link.daily-scan</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$SCRIPTS/daily-scan.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>23</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$LINK_DIR/.state/daily-scan.log</string>
    <key>StandardErrorPath</key>
    <string>$LINK_DIR/.state/daily-scan.err</string>
    <key>Nice</key>
    <integer>10</integer>
    <key>LowPriorityIO</key>
    <true/>
</dict>
</plist>
PLIST

# ---- 每周记忆整理 周日 20:00 ----
cat > "$LA_DIR/com.link.weekly-tidy.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.link.weekly-tidy</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$SCRIPTS/weekly-tidy.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Weekday</key>
        <integer>0</integer>
        <key>Hour</key>
        <integer>20</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$LINK_DIR/.state/weekly-tidy.log</string>
    <key>StandardErrorPath</key>
    <string>$LINK_DIR/.state/weekly-tidy.err</string>
    <key>Nice</key>
    <integer>10</integer>
    <key>LowPriorityIO</key>
    <true/>
</dict>
</plist>
PLIST

# ---- 每周灵感产出 周一 08:00 ----
cat > "$LA_DIR/com.link.weekly-inspiration.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.link.weekly-inspiration</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$SCRIPTS/weekly-inspiration.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Weekday</key>
        <integer>1</integer>
        <key>Hour</key>
        <integer>8</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$LINK_DIR/.state/weekly-inspiration.log</string>
    <key>StandardErrorPath</key>
    <string>$LINK_DIR/.state/weekly-inspiration.err</string>
    <key>Nice</key>
    <integer>10</integer>
    <key>LowPriorityIO</key>
    <true/>
</dict>
</plist>
PLIST

# ---- 加载所有 LaunchAgent ----
for plist in com.link.daily-scan com.link.weekly-tidy com.link.weekly-inspiration; do
    launchctl unload "$LA_DIR/$plist.plist" 2>/dev/null || true
    launchctl load "$LA_DIR/$plist.plist" 2>/dev/null || true
    echo "✅ $plist 已安装并加载"
done

echo ""
echo "全部 LaunchAgent 安装完成。"
echo "查看状态: launchctl list | grep com.link"
