"""Descriptive regression on midpoint values of the prior certified increment intervals."""
import csv,math
from pathlib import Path
rows=list(csv.DictReader((Path(__file__).parent/'energy_increment_reference.csv').open()))
for start in (8,10,12):
    pairs=[(int(r['n']),math.log((float(r['Delta_lower'])+float(r['Delta_upper']))/2)) for r in rows if int(r['n'])>=start]
    for name,transform in [('n',float),('sqrt(n)',math.sqrt),('log(n)',math.log)]:
        x=[transform(n) for n,y in pairs];y=[y for n,y in pairs]
        mx=sum(x)/len(x);my=sum(y)/len(y)
        a=sum((u-mx)*(v-my) for u,v in zip(x,y))/sum((u-mx)**2 for u in x);b=my-a*mx
        r2=1-sum((v-a*u-b)**2 for u,v in zip(x,y))/sum((v-my)**2 for v in y)
        print(f'{start}..{pairs[-1][0]} {name:7} slope={a:.9f} R2={r2:.9f}'+(f' factor={math.exp(a):.9f}' if name=='n' else ''))
