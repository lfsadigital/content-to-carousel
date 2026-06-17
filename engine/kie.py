#!/usr/bin/env python3
"""
kie.py - minimal kie.ai image-generation helper (stdlib only).

Auth: reads the API key from the KIE_API_KEY environment variable so the
secret never lives in this file (safe to commit / turn into a skill).

Usage:
  KIE_API_KEY=xxx python3 kie.py submit <request.json>            -> prints taskId
  KIE_API_KEY=xxx python3 kie.py fetch  <taskId> <out.png>        -> poll + download
  KIE_API_KEY=xxx python3 kie.py run    <request.json> <out.png>  -> submit then fetch
  KIE_API_KEY=xxx python3 kie.py credit                           -> print balance

<request.json> is the body for POST /api/v1/jobs/createTask, e.g.
  {"model":"nano-banana-2","input":{"prompt":"...","aspect_ratio":"4:5",
   "resolution":"2K","output_format":"png"}}
"""
import json, os, sys, time, urllib.request, urllib.error

BASE = "https://api.kie.ai"
KEY = os.environ.get("KIE_API_KEY")


def _headers():
    if not KEY:
        sys.exit("ERROR: set KIE_API_KEY in the environment")
    return {"Authorization": f"Bearer {KEY}", "Content-Type": "application/json"}


def _get(path):
    req = urllib.request.Request(BASE + path, headers=_headers())
    with urllib.request.urlopen(req, timeout=40) as r:
        return json.load(r)


def _post(path, body):
    data = json.dumps(body).encode()
    req = urllib.request.Request(BASE + path, data=data, headers=_headers(), method="POST")
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)


def credit():
    print(_get("/api/v1/chat/credit").get("data"))


def submit(req_path):
    body = json.load(open(req_path))
    resp = _post("/api/v1/jobs/createTask", body)
    if resp.get("code") != 200:
        sys.exit(f"submit failed: {resp}")
    tid = resp["data"]["taskId"]
    return tid


def _find_urls(obj):
    """Recursively collect http(s) strings from a nested structure."""
    out = []
    if isinstance(obj, str):
        if obj.startswith("http"):
            out.append(obj)
    elif isinstance(obj, dict):
        for v in obj.values():
            out += _find_urls(v)
    elif isinstance(obj, list):
        for v in obj:
            out += _find_urls(v)
    return out


def fetch(tid, out_path, max_polls=60, interval=5):
    for i in range(max_polls):
        d = _get(f"/api/v1/jobs/recordInfo?taskId={tid}").get("data", {})
        state = d.get("state")
        print(f"poll {i:>2} state={state}", flush=True)
        if state == "success":
            rj = d.get("resultJson") or "{}"
            try:
                parsed = json.loads(rj)
            except Exception:
                parsed = rj
            urls = _find_urls(parsed)
            img = next((u for u in urls if u.lower().split("?")[0].endswith((".png", ".jpg", ".jpeg", ".webp"))), None) or (urls[0] if urls else None)
            if not img:
                sys.exit(f"success but no url found in resultJson: {rj}")
            print("image url:", img)
            dreq = urllib.request.Request(img, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(dreq, timeout=120) as resp, open(out_path, "wb") as f:
                f.write(resp.read())
            print("saved ->", out_path)
            print("credits consumed:", d.get("creditsConsumed"))
            return img
        if state in ("fail", "failed"):
            sys.exit(f"generation failed: {d.get('failMsg')} (code {d.get('failCode')})")
        time.sleep(interval)
    sys.exit("timed out waiting for result")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    cmd = sys.argv[1]
    if cmd == "credit":
        credit()
    elif cmd == "submit":
        print(submit(sys.argv[2]))
    elif cmd == "fetch":
        fetch(sys.argv[2], sys.argv[3])
    elif cmd == "run":
        tid = submit(sys.argv[2])
        print("taskId:", tid)
        fetch(tid, sys.argv[3])
    else:
        sys.exit(__doc__)
