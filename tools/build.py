from pathlib import Path
import xml.etree.ElementTree as xml
import os
os.chdir(Path(__file__).resolve().parents[1])
root = xml.Element("roblox",version="4")
def item(parent, kind, name, file=None):
    node=xml.SubElement(parent,'Item',{'class':kind,'referent':'RBX'+name})
    props=xml.SubElement(node,'Properties')
    xml.SubElement(props,'string',name='Name').text=name
    if file:
        xml.SubElement(props,'ProtectedString',name='Source').text=Path(file).read_text()
    return node
kit=item(root,'Folder','AlumniKit')
module=item(kit,'ModuleScript','Alumni','src/init.lua')
for f in sorted(Path('src').glob('*.lua')):
    if f.stem!='init': item(module,'ModuleScript',f.stem,f)
item(kit,'Script','RaceServer','examples/Demo.server.lua')
item(kit,'LocalScript','RaceClient','examples/Demo.client.lua')
xml.ElementTree(root).write('AlumniKit.rbxmx',encoding='utf-8')
assert len(xml.parse('AlumniKit.rbxmx').findall('.//ProtectedString'))==10
