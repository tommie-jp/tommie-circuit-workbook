import json, os, sys, warnings
warnings.simplefilter('ignore')
from apycula import chipdb
import apycula
fam, dev, pkg, pj = sys.argv[1:5]
db = chipdb.load_chipdb(os.path.join(os.path.dirname(apycula.__file__), fam + '.msgpack.xz'))
table = {name: (row, col, ab) for name, row, col, ab, *_ in db.sip_cst[dev][pkg]}
m = json.load(open(pj))['modules']['top']
bit2cell = {}
for cname, c in m['cells'].items():
    if c['type'] in ('IBUF', 'OBUF', 'IOBUF', 'TBUF', 'ELVDS_OBUF', 'TLVDS_OBUF', 'IOBUF_'):
        for pn in ('O', 'IO', 'I'):
            for b in c['connections'].get(pn, []):
                bit2cell.setdefault(b, []).append((cname, c['attributes'].get('NEXTPNR_BEL')))
ok = bad = 0
for pname, p in m['ports'].items():
    for i, b in enumerate(p['bits']):
        key = pname if len(p['bits']) == 1 else f'{pname}[{i}]'
        if key not in table: continue
        row, col, ab = table[key]
        want = f'X{col}Y{row}/IOB{ab}'
        got = [bel for _, bel in bit2cell.get(b, []) if bel and '/IOB' in bel]
        if want in got: ok += 1
        else:
            bad += 1; print('違う', key, want, bit2cell.get(b))
print(f'SiP の表 {len(table)} 本のうち、表どおりの場所に置かれた {ok} 本、違う {bad} 本')
