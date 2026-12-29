# usage: gpu-clients.py SECONDS   real GPU engine time per process, from the kernel's per-client counters
import glob,os,re,sys,time
def snap():
    c={}
    for d in glob.glob('/proc/[0-9]*/fdinfo'):
        pid=d.split('/')[2]
        try: fds=os.listdir(d)
        except OSError: continue
        for f in fds:
            try: t=open(d+'/'+f).read()
            except OSError: continue
            if 'drm-client-id' not in t: continue
            k=dict(re.findall(r'^([\w-]+):\s*(\d+)',t,re.M))
            if k.get('drm-client-id') in c: continue
            try: n=open('/proc/%s/comm'%pid).read().strip()
            except OSError: n='?'
            c[k['drm-client-id']]=(n,k)
    return c,time.monotonic_ns()
a,t0=snap(); time.sleep(float(sys.argv[1])); b,t1=snap(); dt=t1-t0
tot={}
for i,(n,k) in b.items():
    if i not in a: continue
    for e in ('gfx','compute','dma'):
        d=int(k.get('drm-engine-'+e,0))-int(a[i][1].get('drm-engine-'+e,0))
        if d>0: tot.setdefault(n,{}).setdefault(e,0); tot[n][e]+=100*d/dt
for n,e in sorted(tot.items(),key=lambda x:-sum(x[1].values()))[:7]: print('   %-16s'%n,' '.join('%s=%.1f%%'%x for x in e.items()))
print('   gfx total %.1f%%'%sum(e.get('gfx',0) for e in tot.values()))
for i,(n,k) in b.items():
    if n.startswith('re4') and int(k.get('drm-resident-vram',0))>100000: print('   re4 memory MiB:',{x:int(k[x])//1024 for x in ('drm-resident-vram','drm-resident-gtt','amd-requested-vram','amd-evicted-vram') if x in k})