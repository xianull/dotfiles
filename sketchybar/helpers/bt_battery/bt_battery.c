// 蓝牙配件电量（AirPods / 鼠标 / 键盘）。pmset -g accps 用的同一个私有接口，
// 不需要蓝牙权限。每个电源一行：BAT|名字|Part Identifier(Left/Right/Case/Single 或空)|电量|是否充电
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/ps/IOPowerSources.h>
#include <stdio.h>
#include <string.h>

extern CFTypeRef IOPSCopyPowerSourcesByType(int type);

static void str(CFDictionaryRef d, CFStringRef key, char* buf, size_t len) {
  buf[0] = 0;
  CFTypeRef v = CFDictionaryGetValue(d, key);
  if (v && CFGetTypeID(v) == CFStringGetTypeID())
    CFStringGetCString(v, buf, len, kCFStringEncodingUTF8);
}

static int num(CFDictionaryRef d, CFStringRef key) {
  int n = -1;
  CFTypeRef v = CFDictionaryGetValue(d, key);
  if (v && CFGetTypeID(v) == CFNumberGetTypeID()) CFNumberGetValue(v, kCFNumberIntType, &n);
  if (v && CFGetTypeID(v) == CFBooleanGetTypeID()) n = CFBooleanGetValue(v);
  return n;
}

int main(void) {
  CFTypeRef info = IOPSCopyPowerSourcesByType(0);
  if (!info) return 0;
  CFArrayRef list = IOPSCopyPowerSourcesList(info);
  if (!list) { CFRelease(info); return 0; }
  char type[64], name[256], part[64];
  for (CFIndex i = 0; i < CFArrayGetCount(list); i++) {
    CFDictionaryRef d = IOPSGetPowerSourceDescription(info, CFArrayGetValueAtIndex(list, i));
    if (!d) continue;
    str(d, CFSTR("Type"), type, sizeof type);
    if (strcmp(type, "Accessory Source") != 0) continue;
    str(d, CFSTR("Name"), name, sizeof name);
    str(d, CFSTR("Part Identifier"), part, sizeof part);
    int cap = num(d, CFSTR("Current Capacity"));
    if (!name[0] || cap < 0) continue;
    printf("BAT|%s|%s|%d|%d\n", name, part, cap, num(d, CFSTR("Is Charging")) == 1);
  }
  CFRelease(list);
  CFRelease(info);
  return 0;
}
