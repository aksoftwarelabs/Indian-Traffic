"""Create and validate a Sector 17 case variant. No Godot installation required."""
import argparse, json
from pathlib import Path
def require(ok, message):
    if not ok: raise ValueError(message)
def validate(data):
    cards, places=data['evidence'],data['places']
    require(len(data['stages'])==7 and len(data['hints'])==3,'Expected seven transitions and three hints')
    require(len(cards)<=10 and len(data['suspects'])<=3 and len(data['findings'])<=3,'Layout capacity exceeded')
    require(0<=data['answer']<len(data['suspects']) and 0<=data['finding']<len(data['findings']),'Invalid resolution')
    def bilingual(s):
        require(isinstance(s,str) and len(s.split('|'))==2 and all(v.strip() for v in s.split('|')),f'Missing translation {s}')
    for field in ['title','intro','brief','complaint','twist']:bilingual(data[field])
    for field in ['hints','suspects','findings']:
        for item in data[field]:bilingual(item)
    for place,objective in data['stages']:
        require(not place or place in places,'Missing objective')
        bilingual(objective)
    for x,z,label in places.values():
        require(abs(x)<30 and abs(z)<26,'Destination outside district')
        bilingual(label)
    for key,(time,category,name,description) in cards.items():
        require('~' not in key and key and len(time)==5,'Invalid ID or timestamp')
        for s in [category,name,description]:bilingual(s)
    reachable={'bike'}
    while True:
        count=len(reachable)
        for place,actions in data['actions'].items():
            require(place in places and len(actions)<=3,'Unknown location or too many actions')
            for label,card,needs in actions:
                bilingual(label)
                require(card in cards and set(needs)<=cards.keys(),'Bad evidence reference')
                if set(needs)<=reachable:reachable.add(card)
        if len(reachable)==count:break
    require(reachable==cards.keys(),'Cyclic or inaccessible clues')
    require(set(data['required'])<=reachable,'Missing testimony')
    for diff in ['casual','proof','expert']:
        require(data[diff],'No proof rules')
        for a,b in data[diff]:require(a!=b and {a,b}<=reachable,'Bad connection')
    if 'interviews' in data:
        for who,tree in data['interviews'].items():
            require(who in places and tree['original'] in cards, 'Missing witness or statement')
            for field in ('claim','prompt','other'): bilingual(tree[field])
            require(set(tree['accept'])==set(tree['responses']) and set(tree['accept'])<=reachable, 'Unreachable reply')
            for reply in tree['responses'].values(): bilingual(reply)
    if 'recovery' in data:
        row=data['recovery']
        require(all(len(row[k])==3 for k in ('plates','frames','colours','marks')), 'Recovery requires three bikes')
        require(len(set(row['frames']))==3 and row['correct'] in range(3), 'Recovery must have one solution')
        for text in cards['bike'][3].split('|'):
            require(row['frames'][row['correct']] in text, 'Missing warranty number')
    print(data['id'],len(reachable),'reachable cards, all proof endpoints and translations present')
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('file',type=Path)
    parser.add_argument('--fork',type=Path,help='Write a new uniquely named JSON starter without overwriting')
    opts=parser.parse_args()
    book=json.loads(opts.file.read_text(encoding='utf8'))
    validate(book)
    if opts.fork:
        book['id']=opts.fork.stem
        with opts.fork.open('x',encoding='utf8') as f:json.dump(book,f,ensure_ascii=False,indent=2)
