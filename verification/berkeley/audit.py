"""Run from the disposable Lake workspace after building Verify and Solution."""
from pathlib import Path
import json, re, subprocess
import check

out = Path('evidence')
def require(ok, why):
    if not ok:
        raise SystemExit(why)

def run(args, label):
    with (out / (label+'.log')).open('w') as log:
        p = subprocess.run(args, stdout=log, stderr=subprocess.STDOUT)
    result = (out / (label+'.log')).read_text()
    print(result[-5000:], flush=True)
    require(p.returncode == 0, label+' failed')
    return result

allowed = {'propext','Classical.choice','Quot.sound'}
modules = check.order({p.stem:p for p in Path('.').glob('*.lean')})
require(len(modules)==39, 'unexpected import closure')
for m in modules:
    src = Path(m+'.lean').read_text()
    require(not re.search(r'\b(sorry|admit|native_decide|implemented_by)\b|^\s*axiom\s',src,re.M), m)
native = run(['lake','env','lean','--trust=0','Verify.lean'], 'endpoints')
check.check_axioms(native)
reports = run(['lake','env','lean','--trust=0','Semantic.lean'], 'interfaces')
expected = json.loads(Path('comparator.json').read_text())['theorem_names']
require(len(set(expected))==len(expected)==15, 'expected 15 distinct statements')
require(set(re.findall(r'^theorem (\w+)',Path('Challenge.lean').read_text(),re.M))==set(expected),'wrong frozen set')
groups={
    'D1':['languageAudit','quantifierAudit'],
    'D2':['axiomAudit','frozenModels','frozenFinite'],
    'D3':['separationAudit','replacementAudit','frozenSeparation','frozenReplacement'],
    'D4':['embeddingAudit','frozenFiniteProto','frozenMeaning','frozenProto','frozenBerkeley','frozenClub'],
    'D5':['zeroAudit','frozenInduction','frozenRecursion'],
    'D6':list(check.TARGETS),
    'D7':['tableauAudit','meaningAudit','frozenProof','frozenEntails','frozenSound','frozenComplete']}
deps={}
for name in expected + sum(groups.values(),[]):
    log = native if name in check.TARGETS else reports
    match=re.search("'"+re.escape(name)+r"' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)",log)
    require(match, 'missing axiom report '+name)
    dep={a.strip() for a in (match[1] or '').split(',') if a.strip()}
    require(dep<=allowed, 'unexpected axiom in '+name+str(dep))
    deps[name]=sorted(dep)
for label, names in groups.items():
    print(label,'PASS:',', '.join(names))
(out/'semantic.json').write_text(json.dumps(dict(audits=groups,axioms=deps,modules=modules),indent=2))
