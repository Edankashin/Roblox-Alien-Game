from pathlib import Path
import hashlib,json,csv,sys
root=Path(__file__).resolve().parent
m=json.loads((root/'payload_manifest.json').read_text())
errors=[]
for x in m['files']:
 p=root/x['path']
 if not p.is_file():errors.append('MISSING '+x['path']);continue
 if p.stat().st_size!=x['bytes'] or hashlib.sha256(p.read_bytes()).hexdigest()!=x['sha256']:errors.append('MISMATCH '+x['path'])
rows=list(csv.DictReader((root/'roster_audit.csv').open()))
if len(rows)!=46 or len({x['display_name'] for x in rows})!=46:errors.append('Roster must contain 46 unique archived entries')
for x in rows:
 for rel in (x['original_reference'],x['candidate_reference'],'aliens/'+x['display_name']+'/PROPOSAL.md'):
  if not (root/rel).is_file():errors.append('Missing profile file '+rel)
if errors:
 print('FAIL:\n'+'\n'.join(errors));sys.exit(1)
print(f"PASS: {len(m['files'])} files, 46 complete reference folders. Artistic approval and runtime verification still required.")
