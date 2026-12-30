#!/usr/bin/env python3
"""Link 真抽取 hook — Stop/SessionEnd 触发，读会话记录，自动沉淀画像类记忆。
扫用户消息里的纠正/偏好/决定信号，命中即写 memory/，水位线防重。"""
import os, sys, json, re, glob, subprocess, datetime

LINK = os.path.expanduser("~/link")
MEM = os.path.join(LINK, "memory")
STATE = os.path.join(LINK, ".state")
os.makedirs(MEM, exist_ok=True); os.makedirs(STATE, exist_ok=True)
WM = os.path.join(STATE, "extract-watermark.json")

# 强信号词：用户口语里的纠正/偏好/决定，正常任务指令不该命中
CORRECT_HINT = re.compile(r"(不对|不是这个意思|放反|搞错|弄错|应该是|请你|以后|下次|每次|记得|习惯|偏好|喜欢|讨厌|自查|核对|定稿|就用这个|按这个来|别|不要|改成|换成)")

# 系统注入块前缀，跳过
SYS_PREFIX = ("# AGENTS.md", "<INSTRUCTIONS>", "<app-context>", "<multi_agent", "You are", "<system")

RULES = [
    (r"(不对|不是这个意思|放反|搞错|弄错|应该是|改成|换成|别|不要)", "反馈", "反馈"),
    (r"(请你|以后|下次|每次|记得|习惯|偏好|喜欢|讨厌|自查|核对)", "习惯", "习惯"),
    (r"(定稿|就用这个|按这个来|采用|决定)", "决定", "决定"),
]

def load_wm():
    try: return json.load(open(WM))
    except: return {}

def save_wm(wm): json.dump(wm, open(WM, "w"))

def write_mem(typ, tags, conclusion, detail, source):
    date = datetime.date.today().isoformat()
    n = 1
    while os.path.exists(os.path.join(MEM, f"{date}-{typ}-{n}.md")): n += 1
    fn = f"{date}-{typ}-{n}.md"
    body = "---\n" + f"date: {date}\n" + f"type: {typ}\n" + f"source: {source}\n" + f"tags: [{tags}]\n" + "status: active\n---\n\n" + conclusion + "\n\n" + detail + "\n"
    open(os.path.join(MEM, fn), "w").write(body)
    return fn

def pick_conclusion(text):
    lines = [l.strip() for l in text.split("\n") if l.strip()]
    for l in lines:
        if CORRECT_HINT.search(l):
            return l[:100]
    return lines[0][:100] if lines else ""

def extract_from_messages(msgs, source, wm):
    written = []
    for role, text in msgs:
        if role != "user": continue
        t = text.strip()
        if not t: continue
        if any(t.startswith(p) for p in SYS_PREFIX): continue
        if not CORRECT_HINT.search(t): continue
        for pat, typ, tags in RULES:
            if re.search(pat, t):
                key = f"{source}:{typ}:{datetime.date.today().isoformat()}"
                if wm.get(key): break
                concl = pick_conclusion(t)
                detail = "来源会话（" + source + "）用户原话片段，hook 自动抽取。完整上下文见会话记录。\n\n> " + t[:300]
                fn = write_mem(typ, tags, concl, detail, source)
                wm[key] = 1
                written.append(fn)
                break
    return written

def read_agent-a(wm):
    """DSH: ~/.agent-a/sessions/<workspace>/session-<id>/session.v4.jsonl.zstd"""
    out = []
    files = glob.glob(os.path.expanduser("~/.agent-a/sessions/*/session-*/session.v4.jsonl.zstd"))
    files.sort(key=os.path.getmtime, reverse=True)
    for f in files[:8]:
        try:
            raw = subprocess.run(["zstd", "-dc", f], capture_output=True, timeout=10).stdout.decode("utf-8", "ignore")
            msgs = []
            for line in raw.splitlines():
                try: d = json.loads(line)
                except: continue
                typ = d.get("type", "")
                data = d.get("data", {})
                if typ in ("user/message", "assistant/message"):
                    content = data.get("content", [])
                    role = "user" if "user" in typ else "assistant"
                    for c in content:
                        if isinstance(c, dict) and c.get("type") == "text":
                            text = c.get("text", "").strip()
                            if text and not text.startswith("<system-reminder>"):
                                msgs.append((role, text))
            out.extend(extract_from_messages(msgs, "agent-a", wm))
        except Exception: pass
    return out

def read_agent-d(wm):
    """Codex: ~/.agent-d/sessions/YYYY/MM/DD/rollout-*.jsonl"""
    out = []
    files = glob.glob(os.path.expanduser("~/.agent-d/sessions/*/*/*/rollout-*.jsonl"))
    files.sort(key=os.path.getmtime, reverse=True)
    for f in files[:8]:
        try:
            msgs = []
            for line in open(f):
                try: d = json.loads(line)
                except: continue
                p = d.get("payload", {})
                if d.get("type") == "response_item" and p.get("type") == "message":
                    role = p.get("role", "")
                    content = p.get("content", [])
                    text = " ".join(c.get("text", "") for c in content if isinstance(c, dict))
                    if role in ("user", "assistant"): msgs.append((role, text))
            out.extend(extract_from_messages(msgs, "agent-d", wm))
        except Exception: pass
    return out

def read_agent-c(wm):
    """Antigravity: ~/.agent-c/agent-c/brain/<id>/.system_generated/logs/transcript.jsonl"""
    out = []
    files = glob.glob(os.path.expanduser("~/.agent-c/agent-c/brain/*/.system_generated/logs/transcript.jsonl"))
    files.sort(key=os.path.getmtime, reverse=True)
    for f in files[:8]:
        try:
            msgs = []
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
                    msgs.append(("user", content))
                elif t in ("PLANNER_RESPONSE", "ASSISTANT_RESPONSE"):
                    msgs.append(("assistant", content))
            out.extend(extract_from_messages(msgs, "agent-c", wm))
        except Exception: pass
    return out

def main():
    wm = load_wm()
    written = read_agent-a(wm) + read_agent-d(wm) + read_agent-c(wm)
    save_wm(wm)
    if written:
        print("[extract] 自动沉淀:", ", ".join(written))
        subprocess.run(["bash", os.path.join(LINK, "scripts", "regen-index.sh")], capture_output=True)
        subprocess.run(["git", "-C", LINK, "add", "-A"], capture_output=True)
        subprocess.run(["git", "-C", LINK, "commit", "-q", "-m", "hook自动沉淀" + str(len(written)) + "条"], capture_output=True)
    else:
        print("[extract] 无新沉淀")

if __name__ == "__main__":
    main()
