# Prints average GPU ms per frame for each main-queue batch, over the last ~2.5 s of the recording.
import re,sys
f=open(sys.argv[1],'rb'); f.seek(0,2); n=f.tell(); f.seek(max(0,n-7000000)); f.readline()
rx=re.compile(r'"name": "(SUBMIT|PRESENT)[^"]*", "ph": "X", "tid": "family 0[^"]*", "pid": ".*?", "ts": ([\d.]+), "dur": ([\d.]+)')
ev=sorted((float(m[2]),m[1],float(m[3])/1000) for m in rx.finditer(f.read().decode('utf8','replace')))
end=ev[-1][0]; ev=[e for e in ev if e[0]>end-2.5e6]
frames=[]; cur=[]
for ts,k,d in ev:
    if k=='PRESENT': frames.append((ts,cur)); cur=[]
    else: cur.append(d)
frames=frames[1:]
L=max(set(len(c) for _,c in frames),key=[len(c) for _,c in frames].count)
good=[c for _,c in frames if len(c)==L]
print('%.1f ms/frame, batches: %s'%((frames[-1][0]-frames[0][0])/1000/(len(frames)-1),' '.join('%.1f'%(sum(c[i] for c in good)/len(good)) for i in range(L))))