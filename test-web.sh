#!/bin/sh
set -eu
python3 - <<'PY'
import subprocess,sys,time,json
from urllib.request import urlopen
from urllib.error import HTTPError
base='http://127.0.0.1:8080'
p=subprocess.Popen([sys.executable,'server.py'])
try:
    for _ in range(60):
        if p.poll() is not None: raise RuntimeError('Server exited')
        try:
            page=urlopen(base,timeout=2).read()
            break
        except OSError: time.sleep(.15)
    else: raise RuntimeError('Server timeout')
    assert b'AuraCheck' in page and b'/score' in page
    assert json.load(urlopen(base+'/score',b'1,1,1,1,1,1'))['score']==1299
    assert json.load(urlopen(base+'/score',b'0,0,0,0,0,1'))['status']=='FAIL'
    for path,body,status in [('/score',b'1,2',400),('/score',b'0,0,0,0,0,101',400),('/score',b'x,0,0,0,0,0',400),('/missing',None,404)]:
        try: urlopen(base+path,body)
        except HTTPError as e: assert e.code==status
        else: raise AssertionError(path)
    print('7 web checks passed')
finally:
    p.terminate()
    p.wait()
PY
