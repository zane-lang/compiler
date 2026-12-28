import subprocess,time,statistics as st,sys,random
P='/home/user/compiler/tests/perf/'
T={'nbody.lb':['1500000'],'spectralnorm.lb':['1000'],'stress.opt':open(P+'stress/arguments').read().split(),'galaxy.lb':[]}
for n,a in T.items():
    t={'off':[],'on':[]};o={}
    end=time.time()+13; i=0
    while time.time()<end or i<5:
        for m in (('off','on') if i%2 else ('on','off')):
            s=time.perf_counter(); r=subprocess.run([f'./{m}/{n}',*a],capture_output=True); t[m].append(time.perf_counter()-s)
            assert r.returncode==0,r.stderr
            o[m]=r.stdout
        i+=1
    a_,b=[st.median(t[m]) for m in('off','on')]
    print(f'{n:18} n={i:4} off {a_*1e3:9.2f} ms  on {b*1e3:9.2f} ms  {a_/b:.3f}x  min {min(t["off"])*1e3:.2f}/{min(t["on"])*1e3:.2f}  same={o["off"]==o["on"]}',flush=True)
