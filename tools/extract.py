import re,json,sys
pat=re.compile(r'^\s*AL\["((?:[^"\\]|\\.)*)"\]\s*=\s*"((?:[^"\\]|\\.)*)"', re.M)
kr={}
for f in sys.argv[1:]:
    s=open(f,encoding='utf-8-sig').read()
    for k,v in pat.findall(s): kr[k]=v
json.dump(kr,open('kr.json','w',encoding='utf-8'),ensure_ascii=False,indent=0)
print(len(kr))
