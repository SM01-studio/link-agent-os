#!/usr/bin/env python3
"""Link local-llm 语义提炼 — 读当天 sessions-raw/ 原料，调 llm-engine 独立进程提炼，写 memory/。
本地 GPU 零金钱成本。每次独立进程不跟 agent-a 抢 slot。"""
import os, json, glob, datetime, subprocess, re

LINK = os.path.expanduser("~/link")
MEM = os.path.join(LINK, "memory")
RAW = os.path.join(LINK, ".state", "sessions-raw")
llm-model = "/Users/link/AI-Models/LLM/local-llm-00001-of-00002.llm-model"
LLM_ENGINE = "/usr/local/bin/llm-engine"
TODAY = datetime.date.today().isoformat()
DAY_DIR = os.path.join(RAW, TODAY)

SYSTEM_PROMPT = "你是 Link Agent OS 的记忆抽取器。读一段用户与 agent 的对话，按以下清单提炼用户的画像级记忆。\n\n清单（有则提炼，无则跳过）：\n1. 新偏好或纠正 agent 做法 -> type=习惯 或 反馈\n2. 重要决定 -> type=决定\n3. 踩坑或验证有效做法 -> type=坑\n4. 对 agent 提议的反馈 -> type=反馈\n5. 进行中事项状态变化 -> type=项目\n6. 可复用工作流程 -> type=SKILL\n\n直接输出 JSON 数组，不要其他文字。格式：[{\"type\":\"习惯\",\"tags\":[\"标签\"],\"conclusion\":\"一句话结论50字内\",\"detail\":\"展开说明100字内含用户原话\"}]。没有可提炼的就输出 []。"

def call_llm(text):
    clean = text[:2000].replace(chr(34), "").replace(chr(10), " ")
    prompt = SYSTEM_PROMPT + "\n\n对话原文：" + clean + "\n\n直接输出JSON数组："
    cmd = [
        LLM_ENGINE,
        "-m", llm-model,
        "-p", prompt,
        "--max-tokens", "600",
        "--hide-prompt",
        "--gpu-layers", "all",
        "--ctx-size", "8192",
        "--temp", "0.3",
        "--quiet",
    ]
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=180)
    return result.stdout.strip()

def write_mem(mtype, tags, conclusion, detail):
    os.makedirs(MEM, exist_ok=True)
    date = TODAY
    prefix = date + "-" + mtype
    existing = [f for f in os.listdir(MEM) if f.startswith(prefix)]
    n = len(existing) + 1
    fn = os.path.join(MEM, prefix + "-" + str(n) + ".md")
    content = "---\ntype: " + mtype + "\ntags: [" + tags + "]\ndate: " + date + "\n---\n\n# " + conclusion + "\n\n" + detail + "\n"
    open(fn, "w").write(content)
    return os.path.basename(fn)

def main():
    files = sorted(glob.glob(os.path.join(DAY_DIR, "*.txt")))
    if not files:
        print("[summarize] 今日无原料")
        return
    written = []
    for f in files:
        text = open(f).read()
        try:
            raw = call_llm(text)
            # llm-engine output may have loading banner; extract JSON between first [ and last ]
            out = raw
            start = out.find("[")
            end = out.rfind("]")
            if start == -1 or end == -1 or end <= start:
                continue
            raw_json = out[start:end+1]
            # Clean control characters
            raw_json = re.sub(r"[\x00-\x1f]", " ", raw_json)
            # Try parsing; fallback to per-object extraction
            try:
                items = json.loads(raw_json)
            except json.JSONDecodeError:
                items = []
                for obj_m in re.finditer(r"\{[^{}]*\}", raw_json):
                    try:
                        items.append(json.loads(obj_m.group()))
                    except:
                        pass
            for it in items:
                if isinstance(it, dict) and it.get("type"):
                    fn = write_mem(it["type"], ",".join(it.get("tags", [])), it.get("conclusion", ""), it.get("detail", ""))
                    written.append(fn)
        except Exception as e:
            print("[summarize] " + os.path.basename(f) + " 失败: " + str(e))
    if written:
        subprocess.run(["bash", os.path.join(LINK, "scripts", "regen-index.sh")], capture_output=True)
        subprocess.run(["git", "-C", LINK, "add", "-A"], capture_output=True)
        msg = "local-llm语义提炼" + str(len(written)) + "条"
        subprocess.run(["git", "-C", LINK, "commit", "-q", "-m", msg], capture_output=True)
        print("[summarize] 提炼 " + str(len(written)) + " 条: " + ", ".join(written))
    else:
        print("[summarize] 无可提炼内容")

if __name__ == "__main__":
    main()
