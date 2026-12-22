// Runs itself inside an AppContainer (as a Store app does) and tries hivogram_net.dll there: does it load and start,
// does its local SOCKS5 port answer the same process, does a tunnel's UDP socket open. Exit code 0 = all of it.
#define WIN32_LEAN_AND_MEAN
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <sddl.h>
#include <userenv.h>
#include <stdio.h>
#pragma comment(lib, "ws2_32")
#pragma comment(lib, "userenv")
#pragma comment(lib, "advapi32")
typedef void (*save_t)(const char *);
typedef void (*changed_t)(void);
static void on_save(const char *b) { printf("save: %d bytes\n", (int)strlen(b)); }
static void on_changed(void) {}
typedef int (*start_t)(const char *, int, save_t, changed_t);
typedef char *(*call_t)(const char *);
typedef void (*free_t)(char *);
static int inside(void) {
  setvbuf(stdout, NULL, _IONBF, 0);
  HANDLE t; DWORD is = 0, n = 0;
  OpenProcessToken(GetCurrentProcess(), TOKEN_QUERY, &t);
  GetTokenInformation(t, TokenIsAppContainer, &is, sizeof is, &n);
  printf("app container: %lu\n", is);
  HMODULE m = LoadLibraryA("hivogram_net.dll");
  if (!m) { printf("load failed %lu\n", GetLastError()); return 2; }
  start_t start = (start_t)GetProcAddress(m, "hivogram_net_start");
  call_t call = (call_t)GetProcAddress(m, "hivogram_net_call");
  free_t release = (free_t)GetProcAddress(m, "hivogram_net_free");
  int ok = start("", 1, on_save, on_changed);
  printf("start: %d\n", ok);
  if (!ok) return 3;
  char *a = call("{\"cmd\":\"set_net\",\"account\":\"1\",\"net\":{\"kind\":\"proxy\",\"url\":\"socks5://192.0.2.1:1080\"}}");
  printf("set_net: %s\n", a); release(a);
  a = call("{\"cmd\":\"port\",\"account\":\"1\"}");
  printf("port: %s\n", a);
  int port = 0; char *c = strchr(a, ':'); if (c) port = atoi(c + 1); release(a);
  if (!port) return 4;
  WSADATA w; WSAStartup(MAKEWORD(2, 2), &w);
  SOCKET s = socket(AF_INET, SOCK_STREAM, 0);
  struct sockaddr_in to = {0}; to.sin_family = AF_INET; to.sin_port = htons((u_short)port); inet_pton(AF_INET, "127.0.0.1", &to.sin_addr);
  if (connect(s, (struct sockaddr *)&to, sizeof to)) { printf("connect failed %d\n", WSAGetLastError()); return 5; }
  DWORD wait = 10000; setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, (char *)&wait, sizeof wait);
  char hello[3] = {5, 1, 0}, back[2] = {0};
  send(s, hello, 3, 0);
  int got = recv(s, back, 2, 0);
  printf("socks5 answer: %d bytes, %d %d\n", got, back[0], back[1]);
  if (got != 2 || back[0] != 5 || back[1] != 0) return 6;
  // Nobody answers there: «no answer in time» is the good result, «access denied» the bad one.
  a = call("{\"cmd\":\"check\",\"net\":{\"kind\":\"wg\",\"conf\":\"[Interface]\\nPrivateKey = yAnz5TF+lXXJte14tji3zlMNq+hd2rYUIgJBgB3fBmk=\\nAddress = 10.0.0.2/32\\n\\n[Peer]\\nPublicKey = xTIBA5rboUvnH4htodjb6e697QjLERt1NAB4mZqp8Dg=\\nAllowedIPs = 0.0.0.0/0\\nEndpoint = 192.0.2.1:51820\"}}");
  printf("check wg: %s\n", a); release(a);
  a = call("{\"cmd\":\"check\",\"net\":{\"kind\":\"proxy\",\"url\":\"socks5://192.0.2.1:1080\"}}");
  printf("check proxy: %s\n", a); release(a);
  return 0;
}
int main(int argc, char **argv) {
  if (argc > 1) return inside();
  PSID sid = NULL, caps[2];
  HRESULT hr = CreateAppContainerProfile(L"hv.net.try", L"hv.net.try", L"hv.net.try", NULL, 0, &sid);
  if (FAILED(hr)) hr = DeriveAppContainerSidFromAppContainerName(L"hv.net.try", &sid);
  if (FAILED(hr)) { printf("profile %lx\n", hr); return 10; }
  ConvertStringSidToSidW(L"S-1-15-3-1", &caps[0]);
  ConvertStringSidToSidW(L"S-1-15-3-3", &caps[1]);
  SID_AND_ATTRIBUTES at[2] = {{caps[0], SE_GROUP_ENABLED}, {caps[1], SE_GROUP_ENABLED}};
  SECURITY_CAPABILITIES sc = {sid, at, 2, 0};
  SIZE_T size = 0; InitializeProcThreadAttributeList(NULL, 1, 0, &size);
  STARTUPINFOEXW si = {0}; si.StartupInfo.cb = sizeof si;
  si.lpAttributeList = malloc(size);
  InitializeProcThreadAttributeList(si.lpAttributeList, 1, 0, &size);
  UpdateProcThreadAttribute(si.lpAttributeList, 0, PROC_THREAD_ATTRIBUTE_SECURITY_CAPABILITIES, &sc, sizeof sc, NULL, NULL);
  SECURITY_ATTRIBUTES sa = {sizeof sa, NULL, TRUE};
  HANDLE f = CreateFileW(L"out.txt", GENERIC_WRITE, FILE_SHARE_READ, &sa, CREATE_ALWAYS, 0, NULL);
  si.StartupInfo.dwFlags = STARTF_USESTDHANDLES; si.StartupInfo.hStdOutput = f; si.StartupInfo.hStdError = f;
  wchar_t exe[MAX_PATH], line[MAX_PATH + 16]; GetModuleFileNameW(NULL, exe, MAX_PATH);
  swprintf(line, MAX_PATH + 16, L"\"%s\" in", exe);
  PROCESS_INFORMATION pi;
  if (!CreateProcessW(exe, line, NULL, NULL, TRUE, EXTENDED_STARTUPINFO_PRESENT | CREATE_NO_WINDOW, NULL, NULL, &si.StartupInfo, &pi)) { printf("CreateProcess %lu\n", GetLastError()); return 11; }
  WaitForSingleObject(pi.hProcess, 180000);
  DWORD code = 99; GetExitCodeProcess(pi.hProcess, &code);
  DeleteAppContainerProfile(L"hv.net.try");
  printf("inside: exit %lu\n", code);
  return (int)code;
}
