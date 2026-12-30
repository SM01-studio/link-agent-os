#!/usr/bin/env python3
"""Link session 全文落盘 — hook 触发时把五工具会话全文捞到 .state/sessions-raw/<日期>/。
纯文件搬运，零 token。原料库越全越好，不概括。"""
import os, json, glob, subprocess, datetime, hashlib

LINK = os.path.expanduser("~/link")
RAW = os.path.join(LINK, ".state", "sessions-raw")
os.makedirs(RAW, exist_ok=True)
TODAY = datetime.date.today().isoformat()
DAY_DIR = os.path.join(RAW, TODAY)
os.makedirs(DAY_DIR, exist_ok=True)

def save(tool, sid, text):
    if not text or len(text.strip()) < 50: return
    h = hashlib.md5((tool + sid + text[:200]).encode()).hexdigest()[:8]
    fn = os.path.join(DAY_DIR, f"{tool}-{sid[:12]}-{h}.txt")
    if os.path.exists(fn): return
    open(fn, "w").write(text)

def cap_agent_a():
    """DSH: ~/.agent-a/sessions/<workspace>/session-<id>/session.v4.jsonl.zstd"""
    files = glob.glob(os.path.expanduser("~/.agent-a/sessions/*/session-*/session.v4.jsonl.zstd"))
    files.sort(key=os.path.getmtime, reverse=True)
    for f in files[:15]:
        try:
            sid = os.path.basename(os.path.dirname(f))
            raw = subprocess.run(["zstd", "-dc", f], capture_output=True, timeout=15).stdout.decode("utf-8", "ignore")
            lines = []
            for line in raw.splitlines():
                try: d = json.loads(line)
                except: continue
                # DSH session format: {type: "user/message"|"assistant/message", data: {content: [...]}}
                typ = d.get("type", "")
                data = d.get("data", {})
                if typ in ("user/message", "assistant/message"):
                    content = data.get("content", [])
                    role = "user" if "user" in typ else "assistant"
                    for c in content:
                        if isinstance(c, dict) and c.get("type") == "text":
                            text = c.get("text", "").strip()
                            # Skip system-reminder blocks
                            if text and not text.startswith("<system-reminder>"):
                                lines.append(f"[{role}] {text}")
                elif typ == "tool/call":
                    args = data.get("arguments", "")
                    if args:
                        lines.append(f"[tool-call] {args[:500]}")
                elif typ == "tool/result":
                    msg = data.get("message", {})
                    content = msg.get("content", [])
                    for c in content:
                        if isinstance(c, dict):
                            text = c.get("text", "").strip()
                            if text:
                                lines.append(f"[tool-result] {text[:500]}")
            if lines:
                save("agent-a", sid, "\n".join(lines))
        except Exception: pass

def cap_agent_d():
    """Codex: ~/.agent-d/sessions/YYYY/MM/DD/rollout-*.jsonl"""
    files = glob.glob(os.path.expanduser("~/.agent-d/sessions/*/*/*/rollout-*.jsonl"))
    files.sort(key=os.path.getmtime, reverse=True)
    for f in files[:10]:
        try:
            sid = os.path.basename(f).replace("rollout-", "").replace(".jsonl", "")
            lines = []
            for line in open(f):
                try: d = json.loads(line)
                except: continue
                p = d.get("payload", {})
                if d.get("type") == "response_item" and p.get("type") == "message":
                    role = p.get("role", "")
                    content = p.get("content", [])
                    text = " ".join(c.get("text", "") for c in content if isinstance(c, dict))
                    if role in ("user", "assistant") and text.strip():
                        lines.append(f"[{role}] {text.strip()}")
            if lines:
                save("agent-d", sid, "\n".join(lines))
        except Exception: pass

def cap_agent_c():
    """Antigravity: ~/.agent-c/agent-c/brain/<id>/.system_generated/logs/transcript.jsonl"""
    files = glob.glob(os.path.expanduser("~/.agent-c/agent-c/brain/*/.system_generated/logs/transcript.jsonl"))
    files.sort(key=os.path.getmtime, reverse=True)
    for f in files[:10]:
        try:
            sid = os.path.basename(os.path.dirname(os.path.dirname(os.path.dirname(f))))
            lines = []
            for line in open(f):
                try: d = json.loads(line)
                except: continue
                t = d.get("type", "")
                content = d.get("content", "")
                if isinstance(content, list):
                    content = " ".join(x.get("text", "") for x in content if isinstance(x, dict))
                content = str(content).strip()
                if not content: continue
                if t in ("USER_INPUT", "GENERIC") or "user" in t.lower():
                    lines.append(f"[user] {content}")
                elif t in ("PLANNER_RESPONSE", "ASSISTANT_RESPONSE"):
                    lines.append(f"[assistant] {content}")
            if lines:
                save("agent-c", sid, "\n".join(lines))
        except Exception: pass

def cap_agent_b():
    """Agent Framework B: ~/.agent-b/cli/artifacts/session_<id>/*.json (tool results + conversations)"""
    # Agent Framework B stores session data in cli/artifacts/session_<hash>/
    files = glob.glob(os.path.expanduser("~/.agent-b/cli/artifacts/session_*/*.json"))
    files.sort(key=os.path.getmtime, reverse=True)
    # Group by session
    sessions = {}
    for f in files:
        sid = os.path.basename(os.path.dirname(f))
        if sid not in sessions:
            sessions[sid] = []
        sessions[sid].append(f)
    
    # Take most recent 5 sessions
    recent = sorted(sessions.items(), key=lambda x: max(os.path.getmtime(f) for f in x[1]), reverse=True)[:5]
    for sid, sfiles in recent:
        try:
            lines = []
            for f in sorted(sfiles, key=os.path.getmtime):
                try:
                    d = json.load(open(f))
                    if isinstance(d, dict):
                        # Agent Framework B artifact format varies; extract text content
                        text = d.get("text", "") or d.get("content", "") or d.get("result", "")
                        if isinstance(text, list):
                            text = " ".join(x.get("text", "") for x in text if isinstance(x, dict))
                        text = str(text).strip()
                        if text and len(text) > 20:
                            lines.append(f"[agent-b] {text[:1000]}")
                    elif isinstance(d, str) and len(d) > 50:
                        lines.append(f"[agent-b] {d[:1000]}")
                except: continue
            if lines:
                save("agent-b", sid.replace("session_", ""), "\n".join(lines))
        except Exception: pass

def cap_agent_e():
    """Agent Framework E: ~/.local/share/agent-e/ or ~/.agent-e/ session files"""
    # Try multiple possible locations
    patterns = [
        "~/.local/share/agent-e/project/*/session/*.json",
        "~/.local/share/agent-e/session/*.json",
        "~/.agent-e/sessions/*.json",
    ]
    all_files = []
    for pat in patterns:
        all_files.extend(glob.glob(os.path.expanduser(pat)))
    all_files.sort(key=os.path.getmtime, reverse=True)
    for f in all_files[:10]:
        try:
            sid = os.path.basename(f).replace(".json", "")
            lines = []
            try:
                d = json.load(open(f))
                if isinstance(d, dict):
                    msgs = d.get("messages", d.get("history", []))
                    if isinstance(msgs, list):
                        for m in msgs:
                            role = m.get("role", "")
                            content = m.get("content", "")
                            if isinstance(content, list):
                                content = " ".join(c.get("text", "") for c in content if isinstance(c, dict))
                            if role in ("user", "assistant") and str(content).strip():
                                lines.append(f"[{role}] {str(content).strip()}")
                elif isinstance(d, list):
                    for m in d:
                        role = m.get("role", "")
                        content = m.get("content", "")
                        if isinstance(content, list):
                            content = " ".join(c.get("text", "") for c in content if isinstance(c, dict))
                        if role in ("user", "assistant") and str(content).strip():
                            lines.append(f"[{role}] {str(content).strip()}")
            except:
                # Maybe it's jsonl
                for line in open(f):
                    try:
                        d = json.loads(line)
                        role = d.get("role", "")
                        content = d.get("content", "")
                        if isinstance(content, list):
                            content = " ".join(c.get("text", "") for c in content if isinstance(c, dict))
                        if role in ("user", "assistant") and str(content).strip():
                            lines.append(f"[{role}] {str(content).strip()}")
                    except: continue
            if lines:
                save("agent-e", sid, "\n".join(lines))
        except Exception: pass

def main():
    cap_agent_a(); cap_agent_d(); cap_agent_c(); cap_agent_b(); cap_agent_e()
    n = len([f for f in os.listdir(DAY_DIR) if f.endswith(".txt")])
    print(f"[capture] 今日原料库: {n} 个会话文件 -> {DAY_DIR}")

if __name__ == "__main__":
    main()
