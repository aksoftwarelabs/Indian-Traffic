"""Bundle stills from tools/stills.gd and the same case file into a portable HTML game."""
from pathlib import Path
import json, base64, sys
base=Path(__file__).resolve().parent
img=Path(sys.argv[1])
photos={k:"data:image/jpeg;base64,"+base64.b64encode((img/(k+".jpg")).read_bytes()).decode() for k in "station chief cross owner stand tea clerk driver terminal film0 film1 film2".split()}
case=json.loads((base.parent/"data/shift.json").read_text())
game=(base/"game.html").read_text()
for key,value in (("CASE_DATA",case),("PHOTOS",photos)):
    game=game.replace("/*"+key+"*/",json.dumps(value,ensure_ascii=False).replace("</","<\\/"))
Path(sys.argv[2]).write_text(game)
