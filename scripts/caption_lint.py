#!/usr/bin/env python3
"""caption_lint.py "CAPTION" [--source-text "text baked into the source"] [--title "post title"] [--scene "what the picture shows"]
Mechanical caption checks. It catches slop and rule breaks; it cannot judge whether a hook is good.
FAIL = do not ship. WARN = look at it. The 'descriptive caption' check is a heuristic, a human or the writing test decides.
Rules: 3-8 words; <= 25 chars per line at font 80 (else auto-shrink); no em dashes; no hashtags; <= 2 emoji;
banned AI-tell phrases; no scene description; must not repeat the source's own on-screen text; differs from the title."""
import argparse, re, sys
ap = argparse.ArgumentParser(); ap.add_argument("caption"); ap.add_argument("--source-text", default="")
ap.add_argument("--title", default=""); ap.add_argument("--scene", default="")
a = ap.parse_args(); c = a.caption.replace("\\n", "\n"); flat = " ".join(c.split())
fail, warn = [], []
words = re.findall(r"[\w'’]+", flat)
if not 3 <= len(words) <= 8: fail.append(f"{len(words)} words (need 3-8)")
if any(len(l) > 25 for l in c.split("\n")): warn.append("a line is > 25 chars: make_clip.sh will shrink the font; prefer shorter wording")
if "—" in c or "–" in c or " -- " in c: fail.append("em/en dash (AI tell)")
if "#" in c: fail.append("hashtag in on-screen caption")
emoji = re.findall(r"[\U0001F300-\U0001FAFF\u2600-\u27BF]", c)
if len(emoji) > 2: fail.append("more than 2 emoji")
BANNED = ["you won't believe", "wait for it", "watch till the end", "watch until the end", "mind-blowing", "insane", "unreal", "epic",
          "here's why", "game changer", "game-changer", "must see", "must-see", "goes wrong", "gone wrong", "gone viral", "you need to see",
          "this is why", "buckle up", "let that sink in", "the secret to", "unlock"]
low = flat.lower()
for b in BANNED:
    if b in low: fail.append(f"banned phrase: '{b}'")
if re.search(r"\bnot (just )?\w+[, ]+(but|it's)\b", low): warn.append("reversal framing ('not X, but Y')")
DESC = re.compile(r"^(a|an|the)\s+(man|woman|guy|girl|player|character|police|cop|car|truck|npc|jason|lucia)\b|\b(is|are)\s+\w+ing\b|\b(flips?|crashes|drives?|walks?|shoots?|jumps?|falls?)\s+(on|into|off|down|through|over|at)\b", re.I)
if DESC.search(flat): warn.append("reads like a description of the picture (S1). A caption states a verdict or premise, it does not narrate.")
if a.scene:
    sw = {w.lower() for w in re.findall(r"\w+", a.scene) if len(w) > 3}; cw = {w.lower() for w in words if len(w) > 3}
    if cw and len(sw & cw) / len(cw) > 0.6: fail.append("caption mostly repeats the scene description")
if a.source_text:
    st = " ".join(a.source_text.lower().split())
    if low in st or (len(words) >= 3 and sum(w.lower() in st for w in words) / len(words) > 0.7): fail.append("repeats the source's own on-screen text; add NO caption if the source already has text")
if a.title and " ".join(a.title.lower().split()) == low: fail.append("caption identical to the post title; they must differ")
for f in fail: print("FAIL:", f)
for w in warn: print("WARN:", w)
if fail: sys.exit(1)
print("caption_lint: PASS" + (" (with warnings)" if warn else ""))
