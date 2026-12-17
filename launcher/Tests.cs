using System;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
class Tests{
 static void Assert(bool ok){if(!ok)throw new Exception("Assertion failed");}
 static void Main(){
  string dir=Path.Combine(Path.GetTempPath(),"Thử ManMan "+Guid.NewGuid().ToString("N"));
  Directory.CreateDirectory(dir);
  try{
   foreach(bool src in new[]{false,true}){
    string root=Path.Combine(dir,src?"source":"portable");
    string lua=src?Path.Combine(root,"src"):root;
    string bin=src?Path.Combine(root,"runtime"):root;
    Directory.CreateDirectory(bin);
    Directory.CreateDirectory(Path.Combine(lua,"Modules"));Directory.CreateDirectory(Path.Combine(lua,"Classes"));
    string exe=Path.Combine(bin,"Path of Building-PoE2.exe");
    File.WriteAllText(exe,"exe");
    Assert(Target.Find(exe)==null);
    foreach(var p in new[]{"Launch.lua","Modules/Calcs.lua","Classes/CalcsTab.lua","build.xml"})File.WriteAllText(Path.Combine(lua,p),"original");
    var t=Target.Find(exe);Assert(t.Root==lua&&Target.Find(root).Exe==exe);
    File.WriteAllText(t.Entry,"user");
    try{t.Apply(false);Assert(false);}catch(IOException){}
    Assert(File.ReadAllText(t.Entry)=="user");File.Delete(t.Entry);
    t.Apply(false);t.Apply(false);Assert(File.Exists(t.Marker)&&Directory.GetFiles(t.Folder).Length==8);
    File.Delete(t.Entry);t.Apply(false);Assert(File.ReadAllText(t.Entry).StartsWith("#@"));
    File.WriteAllText(Path.Combine(t.Folder,"custom"),"keep");
    t.Apply(true);Assert(!File.Exists(t.Entry)&&Directory.GetFiles(t.Folder).Length==1);
    foreach(var p in new[]{"Launch.lua","build.xml"})Assert(File.ReadAllText(Path.Combine(lua,p))=="original");
   }
   byte[] data=new byte[1500];data[0]=77;data[1]=90;
   string digest=BitConverter.ToString(SHA256.Create().ComputeHash(data)).Replace("-","").ToLowerInvariant();
   var r=Release.Parse(Encoding.UTF8.GetBytes("{\"tag_name\":\"v9999.0.1\",\"assets\":[{\"name\":\"ManMan-PoB2.exe\",\"size\":1500,\"digest\":\"sha256:"+digest+"\"}]}"));
   Release.Verify(r.NewAsset(),data);
   data[100]=10;try{Release.Verify(r.NewAsset(),data);Assert(false);}catch(InvalidDataException){}
   r.tag_name="v"+BuildInfo.Version;Assert(r.NewAsset()==null);
   string f=Path.Combine(dir,"app.exe");File.WriteAllText(f,"old");string bk=Release.Swap(f,data);
   Assert(File.ReadAllText(bk)=="old"&&File.ReadAllBytes(f).SequenceEqual(data));
   Console.WriteLine("PASS portable, source, conflict, repair, uninstall, JSON, digest, version, backup");
  }finally{Directory.Delete(dir,true);}
 }
}
