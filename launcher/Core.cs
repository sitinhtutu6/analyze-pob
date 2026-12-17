using System;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Collections.Generic;
using System.Text;
using System.Text.RegularExpressions;
using System.Security.Cryptography;
using System.Runtime.Serialization.Json;

class Target {
 public string Root, Exe;
 public static Target Find(string path) {
  if (String.IsNullOrWhiteSpace(path)) return null;
  try {
   path=Path.GetFullPath(path.Trim().Trim('"'));
   bool file=File.Exists(path);
   string dir=file?Path.GetDirectoryName(path):path;
   string[] names={"Path of Building-PoE2.exe","Path of Building (PoE2).exe","Path{space}of{space}Building-PoE2.exe"};
   var bins=from folder in new[]{dir,Path.Combine(dir,"runtime")} from name in names select Path.Combine(folder,name);
   var exe=bins.FirstOrDefault(x=>File.Exists(x)&&(!file||x.Equals(path,StringComparison.OrdinalIgnoreCase)));
   if(exe==null)return null;
   var home=Path.GetDirectoryName(exe);
   foreach(var root in new[]{home,Path.Combine(home,"src"),Path.GetFullPath(Path.Combine(home,"..","src"))})
    if(File.Exists(Path.Combine(root,"Launch.lua")) && File.Exists(Path.Combine(root,"Modules","Calcs.lua")) && File.Exists(Path.Combine(root,"Classes","CalcsTab.lua")))
     return new Target{Root=root,Exe=exe};
  } catch(Exception) {}
  return null;
 }
 public string Entry {get{return Path.Combine(Root,"ManManVN.lua");}}
 public string Folder {get{return Path.Combine(Root,"ManManVN");}}
 public string Marker {get{return Path.Combine(Folder,"installed-by-manman.txt");}}
 public static readonly string[] Files={"engine.lua","report.html","f7-build.png","f7-close.png","f7-view.png","f7-copy.png","f7-hint.png"};
 static byte[] Data(string name) {
  using(var s=Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
  using(var m=new MemoryStream()){if(s==null)throw new IOException(name);s.CopyTo(m);return m.ToArray();}
 }
 public void Apply(bool remove) {
  if(Find(Exe)==null)throw new IOException("PoB2");
  var items=Files.Select(n=>Path.Combine(Folder,n)).Concat(new[]{Entry,Marker}).ToList();
  foreach(string p in new[]{Folder}.Concat(items))
   if ((File.Exists(p)||Directory.Exists(p)) && (File.GetAttributes(p)&FileAttributes.ReparsePoint)!=0)throw new IOException(p);
  bool owned=File.Exists(Marker)&&Regex.IsMatch(File.ReadAllText(Marker).Trim(),@"^ManMan VN [0-9]+\.[0-9]+\.[0-9]+$");
  if(!owned&&(Directory.Exists(Folder)||File.Exists(Entry)))throw new IOException("ManManVN • "+Folder+" (missing or invalid ownership marker)");
  if(remove&&!owned)return;
  var old=items.ToDictionary(p=>p,p=>File.Exists(p)?File.ReadAllBytes(p):null);
  var changed=new Stack<string>();
  try {
   Directory.CreateDirectory(Folder);
   foreach(var path in items) {
    if(remove)File.Delete(path);
    else {
     var bytes=path==Marker?Encoding.ASCII.GetBytes("ManMan VN "+BuildInfo.Version):Data(Path.GetFileName(path));
     if(old[path]!=null&&old[path].SequenceEqual(bytes))continue;
     string temp=path+"."+Guid.NewGuid().ToString("N");
     try {
      File.WriteAllBytes(temp,bytes);
      if(old[path]!=null)File.Replace(temp,path,null);else File.Move(temp,path);
     } finally {if(File.Exists(temp))File.Delete(temp);}
    }
    changed.Push(path);
   }
   if(remove&&!Directory.EnumerateFileSystemEntries(Folder).Any())Directory.Delete(Folder);
  } catch {
   foreach(var p in changed){if(old[p]==null)File.Delete(p);else File.WriteAllBytes(p,old[p]);}
   if(!owned&&Directory.Exists(Folder)&&!Directory.EnumerateFileSystemEntries(Folder).Any())Directory.Delete(Folder);
   throw;
  }
 }
}
public class Asset {public string name, digest; public long size;}
public class Release {
 public string tag_name;
 public Asset[] assets;
 public bool draft, prerelease;
 public const string Binary="ManMan-PoB2.exe";
 public static Release Parse(byte[] bytes) {
  using(var m=new MemoryStream(bytes))return (Release)new DataContractJsonSerializer(typeof(Release)).ReadObject(m);
 }
 public Asset NewAsset() {
  if(draft||prerelease||!Regex.IsMatch(tag_name??"",@"^v[0-9]+\.[0-9]+\.[0-9]+\z")||new Version(tag_name.Substring(1))<=new Version(BuildInfo.Version))return null;
  var a=assets.Single(x=>x.name==Binary);
  if(a.size<1024||a.size>16777216||!Regex.IsMatch(a.digest??"",@"^sha256:[0-9a-f]{64}\z"))throw new InvalidDataException("SHA-256");
  return a;
 }
 public static void Verify(Asset a,byte[] data) {
  using(var h=SHA256.Create()){
   string sha=BitConverter.ToString(h.ComputeHash(data)).Replace("-","").ToLowerInvariant();
   if(data.Length!=a.size||data.Length<2||data[0]!=77||data[1]!=90||"sha256:"+sha!=a.digest)throw new InvalidDataException("SHA-256");
  }
 }
 public static string Swap(string exe,byte[] data) {
  string id=Guid.NewGuid().ToString("N");
  string stage=exe+"."+id+".tmp", backup=exe+"."+id+".bak";
  try {
   using(var f=new FileStream(stage,FileMode.CreateNew,FileAccess.Write))f.Write(data,0,data.Length);
   File.Move(exe,backup);
   try {File.Move(stage,exe);}catch{File.Move(backup,exe);throw;}
   return backup;
  } finally {if(File.Exists(stage))File.Delete(stage);}
 }
}
