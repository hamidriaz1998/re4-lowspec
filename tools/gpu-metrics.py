import struct,time,glob,sys
D='/sys/class/drm/card1/device/'
def rd(p):
    try: return open(D+p).read().strip()
    except Exception as e: return 'ERR %s'%e
print('mclk table:', rd('pp_dpm_mclk').replace('\n',' | ')); print('fclk table:', rd('pp_dpm_fclk').replace('\n',' | ')); print('socclk:', rd('pp_dpm_socclk').replace('\n',' | '))
print('level:', rd('power_dpm_force_performance_level'), 'vbios', rd('vbios_version'))
h=glob.glob(D+'hwmon/hwmon*/')[0]
import os
for f in sorted(os.listdir(h)):
    if f.startswith(('power','freq','in')) :
        try: print(f, open(h+f).read().strip())
        except Exception: pass
for i in range(12):
    b=open(D+'gpu_metrics','rb').read()
    size,fmt,con=struct.unpack_from('<HBB',b)
    if fmt!=2: print('metrics format',fmt,con); break
    u=lambda o,n:struct.unpack_from('<%dH'%n,b,o)
    p=u(40,4); avg=u(64,6); cur=u(76,6); thr=struct.unpack_from('<I',b,108)[0]
    ind=struct.unpack_from('<Q',b,120)[0] if con>=2 and size>=128 else None
    print('v2.%d Tgfx=%s Tsoc=%s act=%s P(sock,cpu,soc,gfx)=%s avg(gfx,soc,u,f,v,d)=%s cur=%s core=%s thr=%#x ind=%s mclk=%s'%(con,u(4,1),u(6,1),u(28,2),p,avg,cur,u(88,8),thr,hex(ind) if ind is not None else None,[l for l in rd('pp_dpm_mclk').split('\n') if '*' in l]))
    time.sleep(0.7)