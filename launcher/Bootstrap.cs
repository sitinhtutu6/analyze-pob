using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

static class Bootstrap {
 static string logPath;
 public static string LogPath {get {return logPath??"(log unavailable)";}}
 public static void Log(string message) {
  try {
   if(logPath==null){
    var dir=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"ManManPoB2");
    Directory.CreateDirectory(dir);logPath=Path.Combine(dir,"startup.log");
   }
   if(File.Exists(logPath)&&new FileInfo(logPath).Length>512000)File.WriteAllText(logPath,"");
   File.AppendAllText(logPath,DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff")+" | "+message+Environment.NewLine);
  }catch {
   try { logPath=Path.Combine(Path.GetTempPath(),"ManMan-PoB2-startup.log");File.AppendAllText(logPath,DateTime.Now+" | "+message+Environment.NewLine); }
   catch {logPath=null;}
  }
 }
 [DllImport("user32.dll",CharSet=CharSet.Unicode)]
 static extern int MessageBoxW(IntPtr hWnd,string text,string caption,uint type);
 static void Notify(string msg){try{MessageBoxW(IntPtr.Zero,msg,"ManMan PoB2 "+BuildInfo.Version,0x00010030);}catch{Console.Error.WriteLine(msg);}}
 [STAThread]static int Main(string[] args){
  bool test=args.Length==1&&args[0]=="--ui-test";
  Log("START "+BuildInfo.Version+" / CLR "+Environment.Version+" / OS "+Environment.OSVersion+" / "+(Environment.Is64BitProcess?"x64":"x86"));
  try {
   Application.SetUnhandledExceptionMode(UnhandledExceptionMode.ThrowException);
   AppDomain.CurrentDomain.UnhandledException+=delegate(object sender,UnhandledExceptionEventArgs e){Log("UNHANDLED "+e.ExceptionObject);};
   if(test){App.RunApp(args,true);Log("UI TEST PASS");return 0;}
   using(var mutex=new Mutex(false,"Local\\ManManPoB2Launcher")){
    bool owned;
    try{owned=mutex.WaitOne(3000);}catch(AbandonedMutexException){owned=true;}
    if(!owned){Log("A launcher is already running");Notify("ManMan đang chạy. Hãy mở cửa sổ từ thanh tác vụ hoặc đóng tiến trình ManMan-PoB2 rồi thử lại.");return 2;}
    try{App.RunApp(args,false);}finally{mutex.ReleaseMutex();}
   }
   Log("EXIT normal");return 0;
  } catch(Exception e){
   Log("FATAL "+e);
   if(!test)Notify("Không thể mở ManMan.\n"+e.Message+"\n\nNhật ký: "+LogPath+"\n\nCó thể dùng Start-ManMan.cmd trong bộ source.");
   return 1;
  }
 }
}
