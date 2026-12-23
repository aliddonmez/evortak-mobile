"""EV-34 relevant backend regression, localhost demo only."""
import subprocess,urllib.request,json
from pathlib import Path
suites=['check_task_history_rules.py','check_task_repeat_rules.py','check_task_rotation_rules.py','check_shopping_participation_rules.py','check_bulk_task_repair_rules.py']
results=[]
for suite in suites:
 req=urllib.request.Request('http://127.0.0.1:8790/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req,timeout=30) as response:assert response.status==200
 run=subprocess.run(['python3','tool/'+suite],capture_output=True,text=True)
 if run.returncode:print(run.stdout[-3500:]+run.stderr[-1500:],flush=True);raise SystemExit(run.returncode)
 count=sum(line.startswith('PASS:') for line in run.stdout.splitlines())
 results.append({'suite':suite,'passed':count});print(suite,count,'passed',flush=True)
Path('/private/tmp/evortak-dev036-regression-results.json').write_text(json.dumps(results,indent=2))
print('ALL REGRESSION CHECKS',sum(v['passed'] for v in results),flush=True)
