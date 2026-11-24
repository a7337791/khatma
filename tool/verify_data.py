#!/usr/bin/env python3
"""Integrity checks for the bundled Quran data. Run from the project root."""
import json, re, sys
base = 'assets/'
EXPECTED = [7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,11,8,3,9,5,4,7,3,6,3,5,4,5,6]
rows = [l.rstrip('\r').split('|', 2) for l in open(base+'quran-uthmani.txt', encoding='utf-8').read().split('\n') if re.match(r'^\d+\|\d+\|', l)]
errors = []
if len(rows) != 6236: errors.append('verse total %d' % len(rows))
prev = (0, 0); counts = {}
for s, a, t in rows:
    s, a = int(s), int(a)
    if not ((s == prev[0] and a == prev[1]+1) or (s == prev[0]+1 and a == 1)): errors.append('order break at %d:%d' % (s, a))
    prev = (s, a); counts[s] = a
for i, c in enumerate(EXPECTED):
    if counts.get(i+1) != c: errors.append('surah %d count %s != %d' % (i+1, counts.get(i+1), c))
pages = json.load(open(base+'pages.json'))
if len(pages) != 604: errors.append('pages %d' % len(pages))
if len(json.load(open(base+'suras.json', encoding='utf-8'))) != 114: errors.append('suras.json length')
# bismillah split must be lossless
T = {(int(s), int(a)): t for s, a, t in rows}
marker = T[(1, 1)].split(' ')[-1]
split = 0
for s in range(2, 115):
    if s == 9: continue
    t = T[(s, 1)]; k = t.find(marker)
    if not (0 < k < 80): errors.append('no bismillah marker in %d:1' % s); continue
    cut = k + len(marker); head, body = t[:cut], t[cut:].strip()
    if head + ' ' + body != t and head + body != t: errors.append('lossy split in %d:1' % s)
    split += 1
print('surahs with separated bismillah:', split, '(expected 112)')
print('ERRORS:' if errors else 'ALL CHECKS PASSED', *errors, sep='\n' if errors else '')
sys.exit(1 if errors else 0)
