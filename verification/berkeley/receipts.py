from pathlib import Path
import re,json
out=Path('evidence')
names=json.loads(Path('comparator.json').read_text())['theorem_names']
locks={'L1':['15 statement comparison', 'deliberate mismatch rejected'],
       'L2':['Lean default','Lean paranoid'],'L3':['con-leche'],
       'L4':['con-ron'],'L5':['nanoda','lean4lean']}
expected=sorted(sum(list(locks.values())[1:],[]))
for task in ['all','comparator']:
    log=(out/(task+'.log')).read_text()
    found=re.findall(r'^(.+) kernel accepts the solution$',log,re.M)
    if sorted(found)!=expected or 'kernel rejected' in log:
        raise SystemExit(f'Bad receipts for {task}: {found}')
    if task=='comparator':
        if 'Your solution is okay!' not in log: raise SystemExit('missing comparator verdict')
        for mod in ['Challenge','Solution']:
            exports=[l for l in log.splitlines() if l.startswith('Exporting ') and l.endswith(' from '+mod)]
            if len(exports)!=1 or sorted(re.findall(r'\bfrozen\w+',exports[0]))!=sorted(names):
                raise SystemExit('Incorrect statement inventory '+mod)
coverage=json.loads((out/'coverage.json').read_text())
if coverage['missing'] or not coverage['selected_unique']: raise SystemExit('Incomplete export')
for lock,details in locks.items(): print(lock,'PASS:',', '.join(details))
(out/'locks.json').write_text(json.dumps(dict(locks=locks,statements=names,export=coverage['export_sha256']),indent=2))
