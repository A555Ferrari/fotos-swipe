"""Reads the Photos library (read only) and copies the small preview images Photos already has.

Originals are never touched and nothing is downloaded from iCloud. "cp -c" makes a clone,
so on the same disk the previews take up almost no extra space.
"""
import collections, glob, json, os, re, sqlite3, subprocess

DATA = os.environ.get('FOTOS_SWIPE_DATA') or os.path.expanduser('~/Library/Application Support/Fotos-Swipe')
IMG = os.path.join(DATA, 'img')
RANK = ['_1_105_c.', '_1_102_', '_1_106_c.', '_1_100_', '_4_5005_c.']  # best preview first


def find_library():
    pics = os.path.expanduser('~/Pictures')
    for name in ('Photos Library', 'Fotos-Mediathek', 'Fotos Library'):
        if os.path.isdir(f'{pics}/{name}.photoslibrary'): return f'{pics}/{name}.photoslibrary'
    found = glob.glob(f'{pics}/*.photoslibrary')
    if len(found) == 1: return found[0]
    raise SystemExit(f'No clear Photos library in ~/Pictures, found {len(found)}.')


def clone(src, name):
    dst = os.path.join(IMG, name)
    if not os.path.exists(dst): subprocess.run(['cp', '-c', src, dst], check=True)
    return name


def main():
    os.makedirs(IMG, exist_ok=True)
    lib = find_library()
    db = sqlite3.connect(f'file:{lib}/database/Photos.sqlite?mode=ro', uri=True)
    cols = {r[1] for r in db.execute('pragma table_info(ZASSET)')}
    shot = 'a.ZISDETECTEDSCREENSHOT' if 'ZISDETECTEDSCREENSHOT' in cols else '0'
    rows = db.execute(f'''select a.ZUUID, a.ZKIND, a.ZDATECREATED+978307200, a.ZDURATION, a.ZFAVORITE, {shot},
        b.ZORIGINALFILENAME, b.ZORIGINALFILESIZE
        from ZASSET a join ZADDITIONALASSETATTRIBUTES b on b.ZASSET=a.Z_PK
        where a.ZTRASHEDSTATE=0 and a.ZHIDDEN=0 order by a.ZDATECREATED desc''').fetchall()
    prev, frames = collections.defaultdict(list), collections.defaultdict(list)
    for folder, _, files in os.walk(lib + '/resources/derivatives'):
        for f in files:
            if not f.endswith('.jpeg'): continue
            uid, path = f[:36], os.path.join(folder, f)
            if '_cvt_t' in f: frames[uid].append(path); continue
            for i, r in enumerate(RANK):
                if r in f: prev[uid].append((i, path)); break
    items, missing = [], 0
    for uid, kind, t, dur, fav, is_shot, name, size in rows:
        if not re.fullmatch(r'[0-9A-F-]{36}', uid) or not prev[uid]: missing += 1; continue
        items.append(dict(id=uid, name=name or uid, video=kind == 1, t=t or 0, dur=dur or 0, fav=bool(fav), shot=bool(is_shot),
                          size=size or 0, img=clone(min(prev[uid])[1], uid + '.jpg'),
                          frames=[clone(f, f'{uid}_{i:02d}.jpg') for i, f in enumerate(sorted(frames[uid]))]))
    if not items: raise SystemExit('No photos found, the old list stays as it is.')
    tmp = os.path.join(DATA, 'items.json.tmp')
    with open(tmp, 'w') as f: json.dump(items, f)
    os.replace(tmp, os.path.join(DATA, 'items.json'))
    used = {n for i in items for n in [i['img'], *i['frames']]}
    for f in os.listdir(IMG):
        if f not in used: os.remove(os.path.join(IMG, f))  # previews of photos that are gone
    print(len(items), 'ready,', missing, 'without a preview')


if __name__ == '__main__': main()
