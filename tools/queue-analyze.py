import re,sys,collections,statistics as st
f=open(sys.argv[1],'rb'); f.seek(0,2); n=f.tell(); f.seek(max(0,n-9000000)); f.readline()
rx=re.compile(r'"name": "(.*?)", "ph": "(.)", "tid": "(.*?)", "pid": ".*?", "ts": ([\d.]+)(?:, "dur": ([\d.]+))?')
ev=[]
for l in f.read().decode('utf8','replace').split('\n'):
    m=rx.search(l)
    if m: ev.append((m[1],m[2],m[3],float(m[4]),float(m[5] or 0)))
t1=max(e[3] for e in ev); t0=max(min(e[3] for e in ev), t1-4e6); ev=[e for e in ev if t0<=e[3]<=t1-2e5]
span=(t1-2e5-t0)/1000
print('window ms',round(span),'events',len(ev))
tot=collections.defaultdict(lambda:[0,0.0])
for a,p,tid,ts,d in ev:
    if p=='X': k=(re.sub(r'0x\w+|[0-9a-f]{12,}|#?\d+','N',a)[:50],re.sub(r', 0{4,}\w+','',tid)[:60]); tot[k][0]+=1; tot[k][1]+=d/1000
for k,v in sorted(tot.items(),key=lambda x:-x[1][1])[:28]: print('%8.1f ms %5.1f%% n=%5d avg=%.3f  %s | %s'%(v[1],100*v[1]/span,v[0],v[1]/v[0],k[0],k[1]))
pres=[e for e in ev if 'PRESENT' in e[0].upper()]
print('present-like',collections.Counter((e[0][:40],e[2][:40]) for e in pres).most_common(6))
# one frame of graphics/compute submissions in order
sub=sorted([e for e in ev if e[0].startswith('SUBMIT') and e[2].startswith('family')],key=lambda e:e[3])
end=sub[-1][3]-100000; print('--- timeline of ~110ms')
for a,p,tid,ts,d in sub:
    if end-110000<ts<end and d>150: print('%9.2f %8.2f ms %-28s %s'%((ts-end+110000)/1000,d/1000,a[:28],tid[:44]))