"""EV-41: affected backend suites, demo loopback only; no production reset."""
import json,subprocess,urllib.request,sys
from pathlib import Path
suites=['check_archive_rules.py','check_finance_v2_rules.py','check_admin_transfer_rules.py','check_notification_rules.py','check_finance_rules.py','check_task_history_rules.py','check_task_repeat_rules.py','check_task_rotation_rules.py','check_shopping_participation_rules.py','check_bulk_task_repair_rules.py']
finance_only='--finance-only' in sys.argv
if finance_only:suites=['check_archive_rules.py','check_finance_v2_rules.py','check_finance_rules.py']
results=[]
for suite in suites:
 req=urllib.request.Request('http://127.0.0.1:8790/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req,timeout=30) as response:assert response.status==200
 run=subprocess.run(['python3','tool/'+suite],capture_output=True,text=True)
 if run.returncode:print(run.stdout[-3000:]+run.stderr[-1500:],flush=True);raise SystemExit(run.returncode)
 n=sum(line.startswith('PASS:') for line in run.stdout.splitlines());results.append({'suite':suite,'passed':n});print(suite,n,'passed',flush=True)
Path('/private/tmp/evortak-dev043-finance-final-results.json' if finance_only else '/private/tmp/evortak-dev043-regression-results.json').write_text(json.dumps(results,indent=2))
print('ALL AFFECTED BACKEND CHECKS',sum(x['passed'] for x in results),flush=True)
