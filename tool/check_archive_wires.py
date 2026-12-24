"""EV-41 actual Dart source adapters; reset only the fixed demo loopback."""
import subprocess,urllib.request
for file in ['test/home_archive_wire_test.dart','test/finance_v2_wire_test.dart','test/admin_transfer_wire_test.dart','test/task_wire_backend_test.dart','test/finance_notification_wire_test.dart']:
 req=urllib.request.Request('http://127.0.0.1:8790/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req,timeout=30) as response:assert response.status==200
 run=subprocess.run(['/opt/homebrew/bin/flutter','test','--no-pub','--dart-define=TASK_WIRE_BACKEND=true',file],capture_output=True,text=True)
 if run.returncode:print(run.stdout[-3500:]+run.stderr[-1000:],flush=True);raise SystemExit(run.returncode)
 print('PASS actual Dart writer:',file,flush=True)
