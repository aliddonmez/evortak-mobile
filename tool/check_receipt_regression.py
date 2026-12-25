"""EV-45: affected backend suites, demo loopback only; no production reset."""
import json,subprocess,urllib.request,sys
from pathlib import Path
suites=['check_archive_rules.py','check_finance_v2_rules.py','check_finance_rules.py','check_household_rules.py']
results=[]
for suite in suites:
 req=urllib.request.Request('http://127.0.0.1:8790/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req,timeout=30) as response:assert response.status==200
 run=subprocess.run(['python3','tool/'+suite],capture_output=True,text=True)
 if run.returncode:print(run.stdout[-3000:]+run.stderr[-1500:],flush=True);raise SystemExit(run.returncode)
 n=sum(line.startswith('PASS:') for line in run.stdout.splitlines());results.append({'suite':suite,'passed':n});print(suite,n,'passed',flush=True)
Path('docs/dogrulama/DEV-047-regresyon-sonuclar.json').write_text(json.dumps(results,indent=2)+'\n')
print('ALL AFFECTED BACKEND CHECKS',sum(x['passed'] for x in results),flush=True)
