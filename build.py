"""Build the standalone Windows launcher. Requires Python 3.9+ and .NET Framework 4.8."""
from pathlib import Path
import os, subprocess, json, re, hashlib
os.chdir(Path(__file__).resolve().parent)
out=Path('dist')
out.mkdir(exist_ok=True)
version=Path('VERSION').read_text().strip()
repo=os.getenv('GITHUB_REPOSITORY','sitinhtutu6/analyze-pob')
if not re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+',version): raise ValueError('VERSION')
if repo and not re.fullmatch(r'[A-Za-z0-9-]+/[A-Za-z0-9_.-]+',repo): raise ValueError('repo')
links=json.loads(Path('docs/settings.json').read_text(encoding='utf-8-sig'))
for url in links.values():
    if url and not re.fullmatch(r'https://[a-zA-Z0-9.-]+/[a-zA-Z0-9_.,%?&=+@/#~-]*',url): raise ValueError('Invalid https link')
info='[assembly:System.Reflection.AssemblyVersion("'+version+'.0")]\nclass BuildInfo {'
for key,value in [('Version',version),('Repo',repo),('Discord',links['discord']),('Donate',links['donate'])]:
    info+='public const string '+key+'='+json.dumps(value)+';\n'
(out/'Info.cs').write_text(info+'}',encoding='ascii')
files=[Path('ManMan/ManManVN.lua')]+sorted(Path('ManMan/ManManVN').glob('*'))
if len(files)!=8: raise ValueError('Unexpected resource list')
for src in files:
    if src.suffix in ['.lua','.html']:
        (out/src.name).write_bytes(re.sub(rb'(ManMan VN |Ch\xe1\xba\xa1y c\xe1\xbb\xa5c b\xe1\xbb\x99 \xc2\xb7 v)\d+\.\d+\.\d+',lambda m:m[1]+version.encode(),src.read_bytes()))
if os.name=='nt':
    csc=[str(Path(os.environ['WINDIR'])/'Microsoft.NET/Framework64/v4.0.30319/csc.exe')]
    runtime=[]
else:
    runtime=[os.environ.get('MONO','mono')]
    csc=runtime+[os.environ['MCS']] if 'MCS' in os.environ else ['mcs']
common=['-langversion:5','-nologo','-codepage:65001','-optimize+','-r:System.Runtime.Serialization.dll','launcher/Core.cs','dist/Info.cs']
if os.name=='nt' or os.getenv('NET48_REF'):
    ref=Path(os.getenv('NET48_REF') or str(Path(os.environ['ProgramFiles(x86)'])/'Reference Assemblies/Microsoft/Framework/.NETFramework/v4.8'))
    if not ref.is_dir(): raise RuntimeError('Install .NET Framework 4.8 Developer Pack')
    common=[c for c in common if not c.startswith('-r:')]
    common+=['-noconfig','-nostdlib+']+['-r:'+str(ref/(a+'.dll')) for a in ['mscorlib','System','System.Core','System.Xml','System.Runtime.Serialization','System.Net.Http','System.Windows.Forms','System.Drawing','System.Configuration']]
common+=['-resource:' +str((out/p.name if p.suffix!='.png' else p))+','+p.name for p in files]
subprocess.run(csc+common+['-out:dist/Tests.exe','launcher/Tests.cs'],check=True)
subprocess.run(runtime+['dist/Tests.exe'],check=True)
app=out/'ManMan-PoB2.exe'
if os.name!='nt' and not os.getenv('NET48_REF'): common+=['-r:System.Net.Http.dll','-r:System.Windows.Forms.dll','-r:System.Drawing.dll']
subprocess.run(csc+common+['-target:winexe','-platform:anycpu','-main:Bootstrap','-win32icon:launcher/logo.ico','-out:'+str(app),'launcher/App.cs','launcher/Bootstrap.cs'],check=True)
if os.name=='nt':
    subprocess.run([str(app.resolve()),'--ui-test'],check=True,timeout=30)
(out/'SHA256SUMS.txt').write_text(hashlib.sha256(app.read_bytes()).hexdigest()+'  '+app.name+'\n',encoding='ascii')
print(app,version,repo or 'OFFLINE')
