import subprocess,os,sys,hashlib
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
S=Path('/tmp/claude-0/s/761127496650/scratchpad'); O=S/'ored'; R=Path('/home/user/compiler')
sys.path.insert(0,str(R/'tests/perf'))
from importlib.machinery import SourceFileLoader
P=SourceFileLoader('perfrun',str(R/'tests/perf/run')).load_module()
Z=str(O/'zanec'); K='depv0Zd29Zi1fc3f27f33b06851'
LB=S/'spec/langbench'; std=S/'stdnew/lib'
subs=['core','math','random']
def lb(name):
    a=['--package',f'{name}={LB}/bin/{name}','--package',f'bench={LB}/lib/bench']
    for s in subs: a+=['--package',f'{K}.{s}={std}/{s}']
    for s in subs:
        for t in subs:
            if s!=t: a+=['--import',f'{K}.{s}:{t}={K}.{t}']
    for p in (name,'bench'):
        for s in subs: a+=['--import',f'{p}:std.{s}={K}.{s}']
    return a+['--import',f'{name}:bench=bench']
def job(j):
    kind,name,mode=j
    env={k:v for k,v in os.environ.items() if not k.startswith('ZANE_') or k=='ZANE_CC'}
    if mode=='on': env['ZANE_ORDERED_REDUCTIONS']='1'
    env['ZANE_CACHE_DIR']=str(O/f'cache-{mode}')
    w=O/mode; w.mkdir(exist_ok=True)
    out=w/f'{name}.{kind}'
    if kind=='lb': cmd=[Z,'--build',out,'--optimize','--root',*lb(name)]
    else:
        pk=['--package',P.HERE/name,*P.libraries(name)]
        link,f=P.library_object(Z,name,w,kind)
        if f: return j,f[:300]
        cmd=[Z,'--build',out,'--optimize',*link,*pk] if kind=='opt' else [Z,'--tier-up',out,*pk]
    r=subprocess.run(list(map(str,cmd)),env=env,capture_output=True,text=True)
    return j,(None if r.returncode==0 else (r.stdout+r.stderr)[:300])
jobs=[(k,n,m) for n in P.programs() for k in('opt','tier1') for m in('off','on')]
jobs+=[('lb',p.name,m) for p in sorted((LB/'bin').iterdir()) for m in('off','on')]
if len(sys.argv)>1: jobs=[j for j in jobs if j[0]+':'+j[1] in sys.argv[1:]]
bad={}
with ThreadPoolExecutor(4) as ex:
    for j,e in ex.map(job,jobs):
        if e: bad[j]=e
for j,e in list(bad.items())[:5]: print('FAIL',j,e)
print('failed',len(bad),'of',len(jobs))
def text(p):
    d=O/f'{p.parent.name}-{p.name}.text'
    subprocess.run(['objcopy','-O','binary','--only-section=.text',str(p),str(d)],check=True)
    return d.read_bytes()
diff=[]
for k,n in sorted({(k,n) for k,n,_ in jobs}):
    a,b=O/'off'/f'{n}.{k}',O/'on'/f'{n}.{k}'
    if a.exists() and b.exists():
        x,y=text(a),text(b)
        if x!=y: diff.append((k,n,len(x),len(y)))
print('differ',len(diff))
for d in diff: print(*d)
