import json, re, os, sys
# usage: dictadd.py <json> <section comment>  -> Dict.lua 에 없는 키만 덧붙인다
p = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'MiniAtlasLootCompact', 'Dict.lua')
dic = open(p, encoding='utf-8').read()
have = set(m.group(1) for m in re.finditer(r'^KR\[(?:"|\')(.*?)(?:"|\')\]', dic, re.M))
BS = chr(92)
def q(s): return '"' + s.replace(BS, BS + BS).replace('"', BS + '"') + '"'
src = json.load(open(sys.argv[1], encoding='utf-8'))
lines = ['KR[%s] = %s' % (q(k), q(v)) for k, v in src.items() if k not in have]
if lines:
    open(p, 'a', encoding='utf-8', newline='\n').write('\n-- ' + sys.argv[2] + '\n' + '\n'.join(lines) + '\n')
print(len(lines))
