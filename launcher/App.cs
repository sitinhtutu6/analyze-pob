using System;
using System.IO;
using System.Drawing;
using System.Windows.Forms;
using System.Diagnostics;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Linq;
using Microsoft.Win32;
using System.Reflection;
using System.Threading;

class App:Form {
 static readonly Color ink=Color.FromArgb(16,21,30), card=Color.FromArgb(31,40,55), mint=Color.FromArgb(108,231,196), muted=Color.FromArgb(174,193,216);
 static readonly string prefs=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"ManManPoB2","launcher.txt");
 bool en,busy; Target target; Release next;
 string Tr(string vi,string eng){return en?eng:vi;}
 Label title,path,help,feedback,up;
 Button choose,start,remove,update,lang;
 CheckBox auto;
 string repo=BuildInfo.Repo;
 string homepage {get{return "https://github.com/"+repo;}}
 Label TextBoxAt(string s,int x,int y,int w,int h,float size,Color color,bool bold=false){
  var c=new Label{Text=s,Location=new Point(x,y),Size=new Size(w,h),Font=new Font("Segoe UI",size,bold?FontStyle.Bold:FontStyle.Regular),ForeColor=color,TextAlign=ContentAlignment.MiddleLeft,AutoEllipsis=true,UseMnemonic=false};Controls.Add(c);return c;
 }
 Button Btn(string s,int x,int y,int w,int h,Action act,bool primary=false){
  var b=new Button{Location=new Point(x,y),Size=new Size(w,h),Text=s,FlatStyle=FlatStyle.Flat,Cursor=Cursors.Hand,BackColor=primary?mint:card,ForeColor=primary?ink:Color.White,Font=new Font("Segoe UI",10,FontStyle.Bold)};
  b.FlatAppearance.BorderSize=0;b.Click+=delegate{try{act();}catch(Exception e){Error(e);}};Controls.Add(b);return b;
 }
 void Error(Exception e){Bootstrap.Log("ERROR "+e);MessageBox.Show(this,e.Message,"ManMan",MessageBoxButtons.OK,MessageBoxIcon.Warning);}
 void Save(){try{Directory.CreateDirectory(Path.GetDirectoryName(prefs));File.WriteAllLines(prefs,new[]{target==null?"":target.Exe,en?"en":"vi",auto.Checked?"yes":"no"});}catch(IOException){}catch(UnauthorizedAccessException){}}
 void Draw(){
  lang.Text=en?"VI":"EN";title.Text=Tr("Mở Path of Building 2","Open Path of Building 2");
  path.Text=target==null?Tr("Chưa tìm thấy PoB2. Chọn file EXE hoặc kéo vào đây.","Choose your PoB2 EXE or drop it here."):target.Exe;
  choose.Text=Tr("Chọn EXE","Browse");start.Text=Tr("Cài và mở PoB2","Install and open PoB2");remove.Text=Tr("Gỡ tích hợp","Remove add-on");
  help.Text=Tr("F6   Chuyên sâu     F7   Menu     F8   Báo cáo     F9   So đồ đã chép     F10   So đồ đang xem","F6   Deep scan     F7   Menu     F8   Report     F9   Clipboard item     F10   Preview item");
  auto.Text=Tr("Kiểm tra cập nhật khi mở","Check updates on startup");
  update.Text=next!=null?Tr("Cập nhật ","Update ")+next.tag_name:Tr("Kiểm tra ngay","Check now");
  update.Enabled=repo!=""&&!busy;auto.Enabled=repo!="";
  start.Enabled=remove.Enabled=target!=null&&(!busy||next==null);
  if(repo=="")up.Text=Tr("Bản thử ngoại tuyến • Chưa liên kết GitHub","Offline build • No GitHub repository");
 }
 void SelectPath(string file){
  var result=Target.Find(file);
  if(result==null){MessageBox.Show(this,Tr("Không nhận diện được PoB2. Hãy chạy PoB2 gốc để cập nhật rồi chọn lại EXE.","PoB2 not recognized. Update the original application and select its EXE again."));return;}
  target=result;Save();feedback.Text="";Draw();
 }
 void Browse(){
  using(var dlg=new OpenFileDialog{Filter="Path of Building 2|*.exe"})if(dlg.ShowDialog(this)==DialogResult.OK)SelectPath(dlg.FileName);
 }
 void Integrate(bool uninstall){
  if(target==null||(busy&&next!=null))return;
  if(uninstall&&MessageBox.Show(this,Tr("Đóng PoB2 trước khi tiếp tục. Gỡ các tệp ManMan tại ","Close PoB2 first. Remove ManMan files at ")+target.Root+"?","ManMan",MessageBoxButtons.YesNo)!=DialogResult.Yes)return;
  target.Apply(uninstall);Save();
  if(!uninstall)Process.Start(new ProcessStartInfo(target.Exe,"\""+target.Entry+"\""){WorkingDirectory=target.Root,UseShellExecute=false});
  feedback.Text=uninstall?Tr("Đã gỡ tích hợp. Build được giữ nguyên.","Add-on removed. Builds preserved."):Tr("Đã mở PoB2. Vào build và nhấn F8.","PoB2 launched. Open a build and press F8.");
 }
 static async Task<byte[]> Fetch(string url){
  using(var client=new HttpClient()){
   ServicePointManager.SecurityProtocol=SecurityProtocolType.Tls12;
   client.Timeout=TimeSpan.FromSeconds(30);client.MaxResponseContentBufferSize=16777216;
   client.DefaultRequestHeaders.UserAgent.ParseAdd("ManMan-PoB2/"+BuildInfo.Version);
   using(var response=await client.GetAsync(url)){
    if(response.StatusCode==HttpStatusCode.NotFound&&url.EndsWith("/releases/latest"))return null;
    response.EnsureSuccessStatusCode();
    return await response.Content.ReadAsByteArrayAsync();
   }
  }
 }
 async void Check(bool manual){
  if(repo==""||busy)return;
  busy=true;Draw();
  try{
   if(next==null){
    up.Text=Tr("Đang kiểm tra GitHub…","Checking GitHub…");
    var payload=await Fetch("https://api.github.com/repos/"+repo+"/releases/latest");
    if(payload==null){up.Text=Tr("Repo chưa có bản phát hành công khai.","No public release available.");return;}
    var r=Release.Parse(payload);
    if(r.NewAsset()==null){up.Text=Tr("Chưa có bản mới hơn trên GitHub.","No newer version on GitHub.");return;}
    next=r;up.Text=Tr("Đã có bản ","Available • ")+r.tag_name;
    if(!manual)return;Draw();
   }
   if(MessageBox.Show(this,Tr("Tải, kiểm tra SHA-256 và khởi động lại với ","Download, verify SHA-256 and restart with ")+next.tag_name+"?\n"+homepage,"ManMan",MessageBoxButtons.YesNo)!=DialogResult.Yes)return;
   up.Text=Tr("Đang tải bản mới…","Downloading…");
   var data=await Fetch(homepage+"/releases/download/"+next.tag_name+"/"+Release.Binary);
   Release.Verify(next.NewAsset(),data);
   string exe=Application.ExecutablePath;
   string checkFile=Path.Combine(Path.GetDirectoryName(exe),"ManMan-check-"+Guid.NewGuid().ToString("N")+".exe");
   try{
    using(var fs=new FileStream(checkFile,FileMode.CreateNew,FileAccess.Write))fs.Write(data,0,data.Length);
    Release.Verify(next.NewAsset(),File.ReadAllBytes(checkFile));
    using(var child=Process.Start(new ProcessStartInfo(checkFile,"--ui-test"){UseShellExecute=false})){
     if(!await Task.Run(()=>child.WaitForExit(30000))||child.ExitCode!=0)throw new IOException(Tr("Bản mới không mở được cửa sổ. Giữ lại phiên bản hiện tại.","New window test failed. Current version kept."));
    }
   }finally{try{File.Delete(checkFile);}catch(IOException){}}
   if(IsDisposed)return;
   string backup=Release.Swap(exe,data);
   try{Process.Start(new ProcessStartInfo(exe){UseShellExecute=false});}
   catch{File.Delete(exe);File.Move(backup,exe);throw;}
   Close();
  }catch(Exception ex){Bootstrap.Log("UPDATE "+ex);up.Text=Tr("Cập nhật không khả dụng. Mở GitHub để tải thủ công.","Update unavailable. Visit GitHub for a manual download.");if(manual)Error(ex);}
  finally{busy=false;if(!IsDisposed)Draw();}
 }
 App(string[] args) {
  SuspendLayout();Text="ManMan  /  PoB2     "+BuildInfo.Version;BackColor=ink;ForeColor=Color.White;
  Font=new Font("Segoe UI",10);ClientSize=new Size(708,472);FormBorderStyle=FormBorderStyle.FixedSingle;MaximizeBox=false;StartPosition=FormStartPosition.CenterScreen;
  AutoScaleMode=AutoScaleMode.Dpi;AutoScaleDimensions=new SizeF(96,96);
  // WinForms can use its default icon. Do not require Shell icon extraction.
  ShowInTaskbar=true;
  TextBoxAt("MANMAN    /    POB2      +      "+BuildInfo.Version,30,17,470,32,11,mint,true);
  lang=Btn("",612,18,66,33,delegate{en=!en;up.Text=feedback.Text="";Save();Draw();});
  title=TextBoxAt("",28,55,646,54,22,Color.White,true);
  path=TextBoxAt("",30,119,515,46,10,muted);path.BackColor=card;path.Padding=new Padding(10,0,0,0);
  choose=Btn("",553,119,125,46,Browse);
  start=Btn("",30,182,472,52,delegate{Integrate(false);},true);
  remove=Btn("",514,182,164,52,delegate{Integrate(true);});
  help=TextBoxAt("",30,243,650,34,9,muted);
  feedback=TextBoxAt("",30,278,650,31,10,mint);
  auto=new CheckBox{ForeColor=Color.White,Bounds=new Rectangle(30,320,430,30)};
  Controls.Add(auto);
  up=TextBoxAt("",30,350,470,42,9,muted);
  update=Btn("",510,328,168,44,delegate{Check(true);});
  int pos=30;
  foreach(var p in new[]{new[]{"GitHub",repo==""?"":homepage},new[]{"Discord",BuildInfo.Discord},new[]{"Donate",BuildInfo.Donate}}){
   if(p[1]=="")continue;
   string url=p[1];Btn(p[0],pos,407,110,36,delegate{Process.Start(new ProcessStartInfo(url){UseShellExecute=true});});pos+=120;
  }
  Btn("Log",402,407,70,36,delegate{Process.Start(new ProcessStartInfo("notepad.exe","\""+Bootstrap.LogPath+"\""){UseShellExecute=false});});
  Btn("F6  /  Demo",482,407,196,36,delegate{Process.Start(new ProcessStartInfo("https://sitinhtutu6.github.io/analyze-pob/demo.html"){UseShellExecute=true});});
  string[] cfg=new string[0];
  try{cfg=File.ReadAllLines(prefs);}catch(Exception){}
  en=cfg.ElementAtOrDefault(1)=="en";
  auto.Checked=repo!=""&&cfg.ElementAtOrDefault(2)!="no";auto.CheckedChanged+=delegate{Save();};
  Shown+=delegate{
   Bootstrap.Log("WINDOW SHOWN");
   if(args.Contains("--ui-test"))return;
   BeginInvoke((Action)delegate{
    if(auto.Checked)Check(false);
    Discover(args,cfg);
   });
  };
  try{AllowDrop=true;}catch(Exception ex){Bootstrap.Log("Drag-drop unavailable "+ex.Message);}
  DragEnter+=delegate(object s,DragEventArgs e){if(e.Data.GetDataPresent(DataFormats.FileDrop))e.Effect=DragDropEffects.Copy;};
  DragDrop+=delegate(object s,DragEventArgs e){SelectPath(((string[])e.Data.GetData(DataFormats.FileDrop))[0]);};
  Draw();ResumeLayout(true);
 }
 async void Discover(string[] args,string[] cfg){
  try{
   var folder=Application.StartupPath;
   var detected=await Task.Run(delegate{
    string key=@"Software\Microsoft\Windows\CurrentVersion\Uninstall\Path of Building Community (PoE2)";
  var candidates=new[]{args.FirstOrDefault(),cfg.FirstOrDefault(),folder,Path.Combine(folder,".."),
    ReadInstallLocation(key),
    Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),"Path of Building Community (PoE2)"),
    Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData),"Path of Building Community (PoE2)")};
    return candidates.Select(Target.Find).FirstOrDefault(x=>x!=null);
   });
   if(IsDisposed||target!=null)return;
   target=detected;
   Bootstrap.Log("PoB2 discovery: "+(target==null?"manual selection required":"found"));Draw();
  }catch(Exception e){Bootstrap.Log("Discovery failed "+e.Message);}
 }
 static string ReadInstallLocation(string key){
  try{return Registry.GetValue(@"HKEY_CURRENT_USER\"+key,"InstallLocation",null) as string;}
  catch(Exception ex){Bootstrap.Log("Registry lookup skipped: "+ex.Message);return null;}
 }
 internal static void RunApp(string[] args,bool test){
  Application.EnableVisualStyles();Application.SetCompatibleTextRenderingDefault(false);
  Bootstrap.Log("Constructing window");
  using(var form=new App(args)){
   if(test){
    bool shown=false;
    form.Shown+=delegate{
     shown=form.Visible;
     form.BeginInvoke((Action)delegate{
      foreach(bool value in new[]{true,false}){
       form.en=value;form.Draw();
       foreach(Control c in form.Controls)if(!form.ClientRectangle.Contains(c.Bounds))throw new Exception("Layout: "+c.Text);
      }
      form.Close();
     });
    };
    Application.Run(form);
    if(!shown)throw new Exception("Window was not shown");
   }else Application.Run(form);
  }
 }
}
