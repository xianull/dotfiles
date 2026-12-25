// 系统岛的唯一数据源：每拍读一次 cpu / 内存 / gpu / 温度 / 网速，只发一个事件。
// 以前是 cpu_load、network_load 两个 provider 加 memory / gpu / cpu_temp 三个 shell 轮询，
// 五个不同步的定时器，岛一拍要重画好几次，每分钟还要 fork 上百个进程。
// 用法: sys_load <事件名> <间隔秒> <网卡>
#include <IOKit/IOKitLib.h>
#include <CoreFoundation/CoreFoundation.h>
#include <math.h>
#include <sys/sysctl.h>
#include <sys/time.h>
#include "../cpu_load/cpu.h"
#include "../network_load/network.h"
#include "../sketchybar.h"

// 内存占用% = 100 - memory_pressure 的 "System-wide memory free percentage"，它读的就是这个 sysctl
static int mem_used(void) {
  int level = 0;
  size_t len = sizeof(level);
  if (sysctlbyname("kern.memorystatus_level", &level, &len, NULL, 0) != 0) return -1;
  return 100 - level;
}

// 和 `ioreg -c IOAccelerator` 里 "Device Utilization %" 取最大值一致
static int gpu_util(void) {
  io_iterator_t it;
  if (IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOAccelerator"), &it) != KERN_SUCCESS)
    return -1;
  int best = -1;
  io_registry_entry_t e;
  while ((e = IOIteratorNext(it))) {
    CFDictionaryRef stats = IORegistryEntryCreateCFProperty(e, CFSTR("PerformanceStatistics"), kCFAllocatorDefault, 0);
    if (stats) {
      if (CFGetTypeID(stats) == CFDictionaryGetTypeID()) {
        CFNumberRef n = CFDictionaryGetValue(stats, CFSTR("Device Utilization %"));
        int v;
        if (n && CFNumberGetValue(n, kCFNumberIntType, &v) && v > best) best = v;
      }
      CFRelease(stats);
    }
    IOObjectRelease(e);
  }
  IOObjectRelease(it);
  return best;
}

// 温度：和 helpers/cpu_temp 同一套私有 HID 接口（不用 root），取最热的传感器
typedef struct __IOHIDEventSystemClient* IOHIDEventSystemClientRef;
typedef struct __IOHIDServiceClient* IOHIDServiceClientRef;
typedef struct __IOHIDEvent* IOHIDEventRef;
IOHIDEventSystemClientRef IOHIDEventSystemClientCreate(CFAllocatorRef);
int IOHIDEventSystemClientSetMatching(IOHIDEventSystemClientRef, CFDictionaryRef);
CFArrayRef IOHIDEventSystemClientCopyServices(IOHIDEventSystemClientRef);
IOHIDEventRef IOHIDServiceClientCopyEvent(IOHIDServiceClientRef, int64_t, int32_t, int64_t);
double IOHIDEventGetFloatValue(IOHIDEventRef, int32_t);
#define HID_TEMPERATURE 15

static IOHIDEventSystemClientRef g_hid;
static CFArrayRef g_sensors;

static void temp_init(void) {
  g_hid = IOHIDEventSystemClientCreate(kCFAllocatorDefault);
  if (!g_hid) return;
  int page = 0xff00, usage = 0x0005;
  CFNumberRef p = CFNumberCreate(NULL, kCFNumberIntType, &page);
  CFNumberRef u = CFNumberCreate(NULL, kCFNumberIntType, &usage);
  const void* keys[] = { CFSTR("PrimaryUsagePage"), CFSTR("PrimaryUsage") };
  const void* vals[] = { p, u };
  CFDictionaryRef match = CFDictionaryCreate(NULL, keys, vals, 2, &kCFTypeDictionaryKeyCallBacks,
                                             &kCFTypeDictionaryValueCallBacks);
  IOHIDEventSystemClientSetMatching(g_hid, match);
  CFRelease(match);
  CFRelease(p);
  CFRelease(u);
}

static int cpu_temp(void) {
  if (!g_hid) return -1;
  if (!g_sensors) g_sensors = IOHIDEventSystemClientCopyServices(g_hid);
  if (!g_sensors) return -1;
  double hottest = 0;
  bool found = false;
  for (CFIndex i = 0; i < CFArrayGetCount(g_sensors); i++) {
    IOHIDServiceClientRef s = (IOHIDServiceClientRef)CFArrayGetValueAtIndex(g_sensors, i);
    IOHIDEventRef ev = IOHIDServiceClientCopyEvent(s, HID_TEMPERATURE, 0, 0);
    if (!ev) continue;
    double v = IOHIDEventGetFloatValue(ev, HID_TEMPERATURE << 16);
    CFRelease(ev);
    // 电池温度也在这组里，明显不对的值丢掉
    if (v > 10 && v < 150 && (!found || v > hottest)) {
      hottest = v;
      found = true;
    }
  }
  if (!found) { // 传感器列表可能失效（睡眠唤醒后），下一拍重新取
    CFRelease(g_sensors);
    g_sensors = NULL;
    return -1;
  }
  return (int)lround(hottest);
}

// 读不到给空串，Lua 那边显示 "--"
static void fmt(char* buf, int v) {
  if (v < 0) buf[0] = '\0';
  else snprintf(buf, 8, "%d", v);
}

int main(int argc, char** argv) {
  float update_freq;
  if (argc < 4 || (sscanf(argv[2], "%f", &update_freq) != 1)) {
    printf("Usage: %s \"<event-name>\" \"<event_freq>\" \"<interface>\"\n", argv[0]);
    exit(1);
  }

  alarm(0);
  struct cpu cpu = { 0 };
  cpu_init(&cpu);
  struct network network;
  network_init(&network, argv[3]);
  temp_init();

  char event_message[512];
  snprintf(event_message, 512, "--add event '%s'", argv[1]);
  sketchybar(event_message);

  char trigger_message[512], mem[8], gpu[8], temp[8];
  // seq：岛上每个组件都订阅这个事件（sketchybar 只给显示着的组件发），Lua 靠它认出同一拍只处理一次
  for (unsigned seq = 0;; seq++) {
    cpu_update(&cpu);
    network_update(&network);
    fmt(mem, mem_used());
    fmt(gpu, gpu_util());
    fmt(temp, cpu_temp());

    snprintf(trigger_message,
             512,
             "--trigger '%s' seq='%u' user_load='%d' sys_load='%02d' total_load='%02d' mem='%s' gpu='%s' temp='%s' "
             "upload='%03d%s' download='%03d%s'",
             argv[1],
             seq,
             cpu.user_load,
             cpu.sys_load,
             cpu.total_load,
             mem,
             gpu,
             temp,
             network.up,
             unit_str[network.up_unit],
             network.down,
             unit_str[network.down_unit]);

    sketchybar(trigger_message);
    usleep(update_freq * 1000000);
  }
  return 0;
}
