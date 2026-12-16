"""변경검토 결과 따로 대조 — PDF 비교분석 프로그램이 찾은 변경과, AI가 두 PDF 글자를 직접 비교한 결과를 맞댄다(읽기만, 아무 파일도 쓰지 않음).
사용: python 대조.py "<이전 견적서 PDF>" "<이번 견적서 PDF>" "<변경검토 결과 폴더(report.json이 있는 곳)>"
필요: Python 3 + pdfplumber(pip install pdfplumber)
내 비교: pdfplumber로 두 PDF의 글자를 줄 단위로 뽑아(겹쳐 찍힌 굵은 글자는 한 글자로, 공백 정리) 문서 전체를 한 줄기로 difflib 비교 → 바뀐 덩어리 목록,
덩어리마다 낱말 단위로 다시 비교해 빠진 낱말 · 생긴 낱말을 구한다. 쪽 머리글(양식 번호 · 표 머리)이 쪽 넘김 때문에 옮겨 간 것은 「쪽 넘김」으로 따로 센다.
대조: ① 프로그램 항목마다 「a → b」의 a 낱말이 어느 덩어리(앞뒤 하나씩 붙여서도)의 이전 쪽, b 낱말이 이후 쪽에 있는지
      ② 내 덩어리 중 실제로 낱말이 바뀐 것마다 프로그램 항목이 다룬 것이 있는지.
결과의 「못 찾음」 · 「내 비교에만 있음」은 원문을 열어 판정한다(굵은 글씨 겹침 · 줄 위치 이동 · 띄어쓰기는 내용 변경 아님)."""
import sys, io, os, re, json, difflib
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8")
import pdfplumber
PREV, NEXT, RES = sys.argv[1:4]
HEAD = re.compile(r"^(NO COMMODITY|Copyright ©|Price Summary$)")   # 쪽마다 되풀이되는 머리글 — 업체 양식에 맞춰 늘린다


def lines(path):
    out = []
    with pdfplumber.open(path) as pdf:
        for pi, p in enumerate(pdf.pages, 1):
            for l in (p.dedupe_chars(tolerance=1).extract_text() or "").split("\n"):
                t = " ".join(l.split())
                if t:
                    out.append((pi, t))
    return out


A, B = lines(PREV), lines(NEXT)
sm = difflib.SequenceMatcher(None, [t for _, t in A], [t for _, t in B], autojunk=False)
hunks = []
for tag, i1, i2, j1, j2 in sm.get_opcodes():
    if tag == "equal":
        continue
    old = [A[i][1] for i in range(i1, i2)]; new = [B[j][1] for j in range(j1, j2)]
    ow, nw = " ".join(old).split(), " ".join(new).split()
    rem, add = [], []
    for t2, a1, a2, b1, b2 in difflib.SequenceMatcher(None, ow, nw, autojunk=False).get_opcodes():
        if t2 != "equal":
            rem += ow[a1:a2]; add += nw[b1:b2]
    hunks.append({"tag": tag, "pa": sorted({A[i][0] for i in range(i1, i2)}), "pb": sorted({B[j][0] for j in range(j1, j2)}),
                  "old": old, "new": new, "rem": rem, "add": add,
                  "page_only": all(HEAD.search(x) for x in old + new)})
for h in hunks:
    if not h["page_only"] and h["rem"] and not h["add"] and all(HEAD.search(x) for x in h["old"]):
        h["page_only"] = True

rep = json.load(open(os.path.join(RES, "report.json"), encoding="utf-8"))
sheet_page = {s["id"]: s.get("key") for s in rep["sheets"]}
items = [{"no": c.get("no") or n, "page": sheet_page.get(c["sheet"]), "kind": c["kind"], "text": c.get("summary") or ""}
         for n, c in enumerate(rep["changes"], 1)]

nz = lambda s: re.sub(r"\s+", "", s)
side_text = lambda hs, side: nz(" ".join(sum((h[side] for h in hs), [])))
covered, rows = set(), []
for it in items:
    t = it["text"].replace("…", "")
    t = re.sub(r"\s+외 \d+(줄)?$", "", re.sub(r"^머리글·바닥글\(여러 쪽\):\s*", "", t))
    # 「→」마다 바로 앞 낱말(이전 값)과 바로 뒤 낱말(이후 값)만 맞댄다 — 값 안의 쉼표(21,000,000 · Oct.,) 때문에 항목을 쪼개지 않는다
    pairs = []
    for m in re.finditer(r"→", t):
        lw = t[:m.start()].split(); rw = t[m.end():].split()
        if lw and rw:
            pairs.append((lw[-1].rstrip(",").lstrip("+-−"), rw[0].rstrip(",").lstrip("+-−")))
    found = None
    pg = [int(x) for x in re.findall(r"\d+", it["page"] or "")]
    order = sorted(range(len(hunks)), key=lambda h: (0 if set(pg) & set(hunks[h]["pa"] + hunks[h]["pb"]) else 1, h in covered, h))   # 같은 쪽 · 아직 안 쓴 덩어리부터
    for hi in order:
        for span in ([hi], [hi, hi + 1], [hi - 1, hi], [hi - 1, hi, hi + 1]):
            span = [x for x in span if 0 <= x < len(hunks)]
            O, N = side_text([hunks[x] for x in span], "old"), side_text([hunks[x] for x in span], "new")
            if pairs:
                ok = all((not a or nz(a) in O) and (not b or nz(b) in N) for a, b in pairs) and any(a != b for a, b in pairs)
            else:
                body = nz(re.sub(r"^(추가|삭제|이동|머리글·바닥글\(여러 쪽\)):\s*", "", t).split(" 외 ")[0])[:16]
                ok = bool(body) and (body in O or body in N)
            if ok:
                found = span; break
        if found:
            break
    if found:
        covered.update(found)
    rows.append({"no": it["no"], "page": it["page"], "kind": it["kind"], "text": t[:80], "ok": bool(found)})

real = [hi for hi, h in enumerate(hunks) if not h["page_only"] and (h["rem"] or h["add"])]
mine_only = [hi for hi in real if hi not in covered]
print(f"프로그램 {len(items)}건 · 내 비교에서 낱말이 바뀐 덩어리 {len(real)}개(쪽 넘김 머리글 {sum(1 for h in hunks if h['page_only'])}개 뺌)")
print(f"프로그램 항목 중 내 비교와 맞음 {sum(r['ok'] for r in rows)} / 못 찾음 {sum(not r['ok'] for r in rows)}")
for r in rows:
    if not r["ok"]:
        print(f"  ✗ 프로그램 #{r['no']} {r['page']} {r['kind']} | {r['text']}")
print(f"내 비교에만 있는 덩어리 {len(mine_only)}개")
for hi in mine_only:
    h = hunks[hi]
    print(f"  + p{h['pa']}→p{h['pb']} | 빠짐: {' '.join(h['rem'])[:90]} | 생김: {' '.join(h['add'])[:90]}")
