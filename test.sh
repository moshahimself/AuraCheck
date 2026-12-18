#!/bin/sh
set -eu
python3 - <<'PY'
import json, subprocess, os
def run(*a):
    return subprocess.run(['./aura.exe' if os.name=='nt' else './aura',*map(str,a)],capture_output=True)
def score(*a):
    return json.loads(run(*a).stdout)
ranks=['Certified NPC','Aura Bankrupt','Background Character','Decent Human','Main Character','Campus Celebrity','Aura Merchant','Final Boss']
limits=[0,500,1000,1500,2500,4000,6000]
for i,t in enumerate(limits):
    for value in (t-1,t,t+1):
        # Find a combination of 150, 25 and -101 that hits this exact score.
        n=next(n for n in range(101) if (value-1000+101*n)>=0 and (value-1000+101*n)%25==0)
        a,b=divmod((value-1000+101*n)//25,6)
        k=i+int(value>=t)
        d=score(a,0,0,0,b,n)
        assert d==dict(score=value,rank=ranks[k],status='PASS' if value>=1000 else 'FAIL',
            next=ranks[k+1] if k<7 else None,gap=limits[k]-value if k<7 else 0),d
for i,w in enumerate([150,75,100,50,25,-101]):
    x=[0]*6
    x[i]=100
    assert score(*x)['score']==1000+100*w
for bad in ['-1','1.5','x',101,'','9999999999']:
    assert run(bad,0,0,0,0,0).returncode==2
assert run().returncode==run(*([0]*7)).returncode==2
print('35 calculator checks passed')
PY
