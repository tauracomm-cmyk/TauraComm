#include <windows.h>
#include <stdio.h>
BOOL CALLBACK cb(HWND h,LPARAM l){
 if(!IsWindowVisible(h))return 1;
 DWORD pid;GetWindowThreadProcessId(h,&pid);
 HANDLE p=OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION,FALSE,pid);
 char path[2048];DWORD len=sizeof path;
 if(p && QueryFullProcessImageNameA(p,0,path,&len) && (strstr(path,"fcadefbneo.exe") || strstr(path,"SF2HD.exe"))){
  RECT r;GetWindowRect(h,&r);
  if(r.right-r.left < 400 || r.bottom-r.top < 300){ if(p)CloseHandle(p); return 1; }
  printf("%s %ld %ld %ld %ld\n", path, r.left, r.top, r.right, r.bottom);
  if(r.left!=-1092 || r.top!=-1080 || (r.right-r.left)!=1920 || (r.bottom-r.top)!=1080){
    LONG style=GetWindowLong(h,GWL_STYLE);
    printf("style %ld\n", style);
    SetWindowPos(h,HWND_TOP,-1092,-1080,1920,1080,SWP_SHOWWINDOW|SWP_FRAMECHANGED);
    GetWindowRect(h,&r);
    printf("after %ld %ld %ld %ld\n", r.left, r.top, r.right, r.bottom);
  }
 }
 if(p)CloseHandle(p);return 1;
}
int main(){EnumWindows(cb,0);return 0;}
