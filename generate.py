"""Generate deterministic, fictional workloads. No input files or network."""
from pathlib import Path

def save(name, rows):
    Path(name + '.txt').write_text(''.join(' '.join(map(str,row))+'\n' for row in rows))

save('votes', [[20,1001,0]] + [[24,1 if i%2==0 else 2+i%3,0] for i in range(1001)])
day = [[1,6,0],[3,0,0],[4,0,0]]
day += [[8,i,0] for i in range(7,30)]
day += [[9,i,1+i%4] for i in range(1,20)]
day += [[11,29,0],[9,29,2]]
day += [[7,0,0] for _ in range(8)]
day += [[10,i,0] for i in range(1,29)]
save('day', day + [[12,0,0]])
save('flow', [[20,3,1],[23,0,0],[24,1,0],[24,2,0],[24,1,0],[25,0,0],
              [21,5,0],[24,2,0],[24,2,0],[24,1,0],[24,2,0],[25,0,0]])
save('oracle', [[10000,10100,10100,10100,10201,10301,20101,20101,20101,20101,20202,20302]])
