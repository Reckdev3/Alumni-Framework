from pathlib import Path
from lupa import LuaRuntime
import os
os.chdir(Path(__file__).resolve().parents[1])
lua = LuaRuntime()
for path in Path('.').rglob('*.lua'):
    lua.compile(path.read_text())
lua.execute("""
local C,R = dofile('src/Core.lua'), dofile('src/Rounds.lua')
local s=C.runner(0)
assert(C.tick(s,1,true) and s.energy==84)
assert(not C.tick(s,8,true) and s.energy==0)
assert(not C.spend(s,'Dash',8,2,20))
C.tick(s,20,false)
assert(s.energy==100)
assert(C.spend(s,'Dash',20,2,20))
assert(not C.spend(s,'Dash',21,2,20))
assert(C.spend(s,'Dash',22,2,20) and s.energy==60)
local r=C.race(2,2,5)
assert(not C.pass(r,1,4))
assert(not C.pass(r,2,6))
assert(C.pass(r,1,7) and not C.pass(r,1,7))
assert(C.pass(r,2,8) and r.lap==2)
assert(C.pass(r,1,9) and C.pass(r,2,10) and r.time==5)
assert(not C.pass(r,2,12))
local q={'a','b','c'}
assert(#R.take(q,4,4)==0)
assert(R.take(q,1,2)[2]=='b' and q[1]=='c')
local rows=R.results({[{Name='Ada'}]=r,[{Name='Ben'}]={time=3},[{Name='Cy'}]={}})
assert(#rows==2 and rows[1].name=='Ben')
""")
print("Syntax and 16 logic checks passed")
