#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <sys/stat.h>
#import <sys/sysctl.h>
#import <sys/mount.h>
#import <sys/socket.h>
#import <sys/ioctl.h>
#import <netinet/in.h>
#import <arpa/inet.h>
#import <mach-o/dyld.h>
#import <mach/mach.h>
#import <spawn.h>
#import <dirent.h>
#import <objc/runtime.h>
#import <signal.h>
#import <pthread.h>
#import <libkern/OSCacheControl.h>

// ═══════════════════════════════════════════════════════════════════════════════
//  HideJB v3.0 — Ultimate Jailbreak Detection Bypass
//  Covers ALL known detection methods used by ANY app (banking, games, etc.)
//
//  ┌─────────────────────────────────────────────────────────────────────────┐
//  │  CATEGORY A: FILE SYSTEM (L1-L8, L18, L20-L22)                        │
//  │  150+ paths, stat/lstat/access/open/fopen/opendir/statfs              │
//  │  NSFileManager, directory listings, /proc filesystem                   │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY B: URL SCHEMES (L9)                                          │
//  │  11 schemes: cydia/sileo/zbra/filza/trollstore/flex/undecimus etc.     │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY C: DYLD (L10)                                                │
//  │  _dyld_image_count, _dyld_get_image_name, _dyld_get_image_header      │
//  │  _dyld_register_func_for_add_image                                     │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY D: DLOPEN/DLSYM/DLADDR (L11)                                │
//  │  Block loading JB dylibs, spoof dladdr results, hide objc_getClass     │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY E: SANDBOX/ROOT (L13, L14, L19)                             │
//  │  fork/system/popen/posix_spawn, statfs, getuid/geteuid spoof          │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY F: ANTI-DEBUG (L17)                                          │
//  │  sysctl P_TRACED, ptrace PT_DENY_ATTACH                               │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY G: ENVIRONMENT (L16)                                         │
//  │  getenv, NSProcessInfo, environ pointer                                │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY H: SYMLINKS (L15)                                            │
//  │  readlink, realpath                                                    │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY I: ObjC RUNTIME                                              │
//  │  objc_getClass, NSClassFromString for JB classes                       │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY J: NETWORK/PORTS                                             │
//  │  Socket connect() to SSH(22), Frida(27042), Cycript(6666)             │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY K: MACH KERNEL                                               │
//  │  task_info, host_get_special_port, exception ports,                    │
//  │  IOSurfaceRootUserClient                                               │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY L: SERVER-SIDE / INTEGRITY                                   │
//  │  HTTP body+header cleaning, NSURLSession data/upload tasks,            │
//  │  RoC-J pattern, UIDevice spoofing                                      │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY M: STRING DETECTION (L23)                                    │
//  │  NSString rangeOfString, containsString for JB keywords               │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY N: ANTI-TERMINATION                                          │
//  │  Block exit/abort/kill/terminateWithSuccess/pthread_kill               │
//  ├─────────────────────────────────────────────────────────────────────────┤
//  │  CATEGORY O: JB DETECTION LIBRARIES                                    │
//  │  JailMonkey (React Native), JailbreakChecker, DTTJailbreakDetection   │
//  └─────────────────────────────────────────────────────────────────────────┘
// ═══════════════════════════════════════════════════════════════════════════════

extern void HideJB_showPanel();

static BOOL gEnabled = YES;
static BOOL gBypassFileChecks = YES;
static BOOL gBypassURLSchemes = YES;
static BOOL gBypassDyld = YES;
static BOOL gBypassSandbox = YES;
static BOOL gBypassSysctl = YES;
static BOOL gBypassEnvVars = YES;
static BOOL gBypassDlopen = YES;
static BOOL gBypassSymlinks = YES;
static BOOL gBypassRootFS = YES;
static BOOL gBypassProc = YES;
static BOOL gBypassObjCRuntime = YES;
static BOOL gBypassNetwork = YES;
static BOOL gBypassMachKernel = YES;
static BOOL gBypassServerSide = YES;
static BOOL gBypassAntiTerm = YES;
static BOOL gBypassJBLibs = YES;

void HideJB_setEnabled(BOOL e)        { gEnabled = e; }
void HideJB_setFileChecks(BOOL e)     { gBypassFileChecks = e; }
void HideJB_setURLSchemes(BOOL e)     { gBypassURLSchemes = e; }
void HideJB_setDyld(BOOL e)           { gBypassDyld = e; }
void HideJB_setSandbox(BOOL e)        { gBypassSandbox = e; }
void HideJB_setSysctl(BOOL e)         { gBypassSysctl = e; }
void HideJB_setEnvVars(BOOL e)        { gBypassEnvVars = e; }
void HideJB_setDlopen(BOOL e)         { gBypassDlopen = e; }
void HideJB_setSymlinks(BOOL e)       { gBypassSymlinks = e; }
void HideJB_setRootFS(BOOL e)         { gBypassRootFS = e; }
void HideJB_setProc(BOOL e)           { gBypassProc = e; }
void HideJB_setObjCRuntime(BOOL e)    { gBypassObjCRuntime = e; }
void HideJB_setNetwork(BOOL e)        { gBypassNetwork = e; }
void HideJB_setMachKernel(BOOL e)     { gBypassMachKernel = e; }
void HideJB_setServerSide(BOOL e)     { gBypassServerSide = e; }
void HideJB_setAntiTerm(BOOL e)       { gBypassAntiTerm = e; }
void HideJB_setJBLibs(BOOL e)         { gBypassJBLibs = e; }

BOOL HideJB_isEnabled()          { return gEnabled; }
BOOL HideJB_fileChecksOn()       { return gBypassFileChecks; }
BOOL HideJB_urlSchemesOn()       { return gBypassURLSchemes; }
BOOL HideJB_dyldOn()             { return gBypassDyld; }
BOOL HideJB_sandboxOn()          { return gBypassSandbox; }
BOOL HideJB_sysctlOn()           { return gBypassSysctl; }
BOOL HideJB_envVarsOn()          { return gBypassEnvVars; }
BOOL HideJB_dlopenOn()           { return gBypassDlopen; }
BOOL HideJB_symlinksOn()         { return gBypassSymlinks; }
BOOL HideJB_rootFSOn()           { return gBypassRootFS; }
BOOL HideJB_procOn()             { return gBypassProc; }
BOOL HideJB_objcRuntimeOn()      { return gBypassObjCRuntime; }
BOOL HideJB_networkOn()          { return gBypassNetwork; }
BOOL HideJB_machKernelOn()       { return gBypassMachKernel; }
BOOL HideJB_serverSideOn()       { return gBypassServerSide; }
BOOL HideJB_antiTermOn()         { return gBypassAntiTerm; }
BOOL HideJB_jbLibsOn()           { return gBypassJBLibs; }


// ═══════════════════════════════════════════════════════════════════════════════
//  MASTER PATH DATABASE — 170+ paths from all known jailbreaks
// ═══════════════════════════════════════════════════════════════════════════════

static NSArray *jbPaths() {
    static NSArray *paths = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        paths = @[
            @"/Applications/Cydia.app",
            @"/Applications/Sileo.app",
            @"/Applications/Zebra.app",
            @"/Applications/Installer.app",
            @"/Applications/Filza.app",
            @"/Applications/iFile.app",
            @"/Applications/MTerminal.app",
            @"/Applications/NewTerm.app",
            @"/Applications/blackra1n.app",
            @"/Applications/TrollHelper.app",
            @"/Applications/FakeCarrier.app",
            @"/Applications/Icy.app",
            @"/Applications/IntelliScreen.app",
            @"/Applications/MxTube.app",
            @"/Applications/RockApp.app",
            @"/Applications/SBSettings.app",
            @"/Applications/WinterBoard.app",
            @"/Applications/Dopamine.app",
            @"/Applications/Dopamine2.app",
            @"/Applications/Palera1n.app",
            @"/Applications/palera1n.app",
            @"/Applications/Serotonin.app",
            @"/Applications/XinaA15.app",
            @"/Applications/Xina.app",
            @"/Applications/Checkra1n.app",
            @"/Applications/TrollStore.app",
            @"/Applications/TrollStorePro.app",
            @"/Applications/Flex3.app",
            @"/Applications/Flex.app",
            @"/Applications/FlexPatch.app",
            @"/Applications/com.johncoates.Flex.app",
            @"/bin/bash",
            @"/bin/sh",
            @"/etc/apt",
            @"/etc/apt/sources.list",
            @"/etc/apt/sources.list.d",
            @"/etc/master.passwd",
            @"/etc/profile.d",
            @"/etc/rc.d",
            @"/etc/ssh/sshd_config",
            @"/etc/sudoers",
            @"/etc/dpkg",
            @"/var/jb",
            @"/var/jb/Applications/Dopamine.app",
            @"/var/jb/basebin",
            @"/var/jb/basebin/systemhook.dylib",
            @"/var/jb/.installed_dopamine",
            @"/var/jb/.installed_palera1n",
            @"/var/jb/.installed_serotonin",
            @"/var/jb/.installed_xina",
            @"/var/jb/.roothide",
            @"/var/jb/Library/LaunchDaemons/com.opa334.dopamined.plist",
            @"/var/jb/Library/MobileSubstrate/DynamicLibraries/RootHide.plist",
            @"/var/jb/Library/MobileSubstrate/DynamicLibraries/Flex.dylib",
            @"/var/jb/Library/MobileSubstrate/DynamicLibraries/Flex.plist",
            @"/var/jb/usr/bin/jailbreakd",
            @"/var/jb/usr/bin/trollstorehelper",
            @"/var/jb/usr/lib/systemhook.dylib",
            @"/var/jb/usr/lib/TweakInject/Flex.dylib",
            @"/var/jb/usr/lib/TweakInject/RootHide.dylib",
            @"/var/jb/usr/libexec/jailbreakd",
            @"/private/var/jb",
            @"/private/var/jb/Applications/Dopamine.app",
            @"/private/var/jb/basebin",
            @"/private/var/jb/.installed_dopamine",
            @"/private/var/jb/.installed_xina",
            @"/private/var/jb/.roothide",
            @"/.roothide",
            @"/.jbroot",
            @"/.jbroot_version",
            @"/private/var/mobile/Library/.jbroot",
            @"/var/mobile/Library/.jbroot",
            @"/usr/bin/jbroot",
            @"/usr/local/bin/jbroot",
            @"/private/var/containers/Bundle/Application/.TrollStore",
            @"/var/containers/Bundle/Application/.TrollStore",
            @"/private/var/mobile/Library/TrollStore",
            @"/var/mobile/Library/TrollStore",
            @"/_TrollStore",
            @"/private/preboot/.installed_palera1n",
            @"/private/preboot/jb",
            @"/private/preboot/procursus",
            @"/.installed_unc0ver",
            @"/.installed_dopamine",
            @"/.installed_palera1n",
            @"/.installed_serotonin",
            @"/.installed_taurine",
            @"/.installed_trollstore",
            @"/.installed_xina",
            @"/.bootstrapped_electra",
            @"/.cydia_no_stash",
            @"/usr/sbin/sshd",
            @"/usr/bin/ssh",
            @"/usr/bin/sshd",
            @"/private/etc/ssh/sshd_config",
            @"/usr/libexec/sshd-keygen-wrapper",
            @"/Library/MobileSubstrate",
            @"/Library/MobileSubstrate/MobileSubstrate.dylib",
            @"/Library/MobileSubstrate/DynamicLibraries",
            @"/Library/PreferenceLoader",
            @"/Library/PreferenceBundles/ABypassPrefs.bundle",
            @"/Library/PreferenceBundles/FlyJBPrefs.bundle",
            @"/Library/PreferenceBundles/ShadowPreferences.bundle",
            @"/Library/LaunchDaemons/com.saurik.Cydia.Startup.plist",
            @"/Library/LaunchDaemons/com.ikey.bbot.plist",
            @"/Library/DevTeamFreeBSD",
            @"/Library/dpkg",
            @"/usr/lib/libjailbreak.dylib",
            @"/usr/lib/libhooker.dylib",
            @"/usr/lib/libsubstitute.dylib",
            @"/usr/lib/substitute-inserter.dylib",
            @"/usr/lib/TweakInject.dylib",
            @"/usr/lib/libellekit.dylib",
            @"/usr/lib/librocketbootstrap.dylib",
            @"/usr/lib/substrate",
            @"/usr/lib/tweakloader.dylib",
            @"/Library/MobileSubstrate/DynamicLibraries/Flex.dylib",
            @"/Library/MobileSubstrate/DynamicLibraries/Flex.plist",
            @"/Library/MobileSubstrate/DynamicLibraries/Shadow.plist",
            @"/Library/MobileSubstrate/DynamicLibraries/ABypass.plist",
            @"/Library/MobileSubstrate/DynamicLibraries/Liberty.plist",
            @"/Library/MobileSubstrate/DynamicLibraries/KernBypass.plist",
            @"/usr/libexec/cydia",
            @"/usr/libexec/cydia/firmware.sh",
            @"/usr/sbin/frida-server",
            @"/usr/bin/cycript",
            @"/usr/bin/apt",
            @"/usr/bin/dpkg",
            @"/usr/bin/ldid",
            @"/usr/bin/jailbreakd",
            @"/usr/share/jailbreak",
            @"/var/cache/apt",
            @"/var/lib/apt",
            @"/var/lib/cydia",
            @"/var/lib/dpkg",
            @"/var/log/syslog",
            @"/var/tmp/cydia.log",
            @"/var/mobile/Library/SBSettings",
            @"/var/mobile/Library/SBSettings/Themes",
            @"/var/stash",
            @"/var/db/stash",
            @"/var/binpack",
            @"/var/checkra1n.dmg",
            @"/var/LIB",
            @"/jb",
            @"/odyssey",
            @"/taurine",
            @"/procursus",
            @"/chimera",
            @"/electra",
            @"/bootstrap",
            @"/binpack",
            @"/private/var/lib/apt",
            @"/private/var/lib/cydia",
            @"/private/var/lib/dpkg",
            @"/private/var/mobile/Library/SBSettings/Themes",
            @"/private/var/stash",
            @"/private/var/tmp/cydia.log",
            @"/private/var/cache/apt",
            @"/private/var/log/syslog",
            @"/private/var/binpack",
            @"/private/etc/apt",
            @"/private/etc/dpkg",
            @"/private/etc/master.passwd",
            @"/private/etc/sudoers",
            @"/private/etc/profile.d",
            @"/private/etc/rc.d",
            @"/System/Library/LaunchDaemons/com.ikey.bbot.plist",
            @"/System/Library/LaunchDaemons/com.saurik.Cydia.Startup.plist",
            @"/proc/1/exe",
            @"/proc/self/exe",
            @"/proc/mounts",
            @"/private/jb_probe.txt",
        ];
    });
    return paths;
}

static BOOL isJailbreakPath(const char *path) {
    if (!path) return NO;
    NSString *nsPath = [NSString stringWithUTF8String:path];
    if (!nsPath) return NO;
    
    for (NSString *jbPath in jbPaths()) {
        if ([nsPath isEqualToString:jbPath] || [nsPath hasPrefix:jbPath]) {
            return YES;
        }
    }
    
    NSString *lower = [nsPath lowercaseString];
    NSArray *keywords = @[
        @"cydia", @"substrate", @"jailbreak", @"jailbroken",
        @"tweakinject", @"libhooker", @"substitute", @"ellekit",
        @"checkra1n", @"unc0ver", @"electra", @"chimera",
        @"taurine", @"odyssey", @"sileo", @"zebra",
        @"procursus", @"frida", @"cycript", @"dopamine",
        @"palera1n", @"serotonin", @"xinaa15", @"xina",
        @"trollstore", @"roothide", @".jbroot", @"jbroot",
        @"basebin", @"systemhook", @"jailbreakd",
        @"kernbypass", @"abypass", @"shadow.plist",
        @"liberty.plist", @"flex.dylib", @"flex.plist",
    ];
    for (NSString *kw in keywords) {
        if ([lower containsString:kw]) return YES;
    }
    
    return NO;
}

static BOOL isJailbreakKeyword(NSString *str) {
    if (!str || str.length == 0) return NO;
    NSString *lower = [str lowercaseString];
    NSArray *blocked = @[
        @"cydia", @"substrate", @"jailbreak", @"jailbroken",
        @"tweakinject", @"libhooker", @"substitute",
        @"dopamine", @"palera1n", @"trollstore",
        @"roothide", @"jbroot", @"basebin",
        @"checkra1n", @"unc0ver", @"taurine",
        @"odyssey", @"chimera", @"electra",
        @"serotonin", @"xina", @"frida", @"cycript",
        @"kernbypass", @"abypass", @"shadow",
        @"ellekit", @"procursus",
    ];
    for (NSString *kw in blocked) {
        if ([lower containsString:kw]) return YES;
    }
    return NO;
}

static NSArray *jbURLSchemes() {
    static NSArray *schemes = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        schemes = @[
            @"cydia://", @"sileo://", @"zbra://", @"filza://",
            @"activator://", @"undecimus://", @"apt-repo://",
            @"trollstore://", @"ts://",
            @"flex://", @"flex3://", @"flexapp://",
        ];
    });
    return schemes;
}

static NSArray *jbDylibKeywords() {
    static NSArray *keywords = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        keywords = @[
            @"substrate", @"substitute", @"TweakInject", @"libhooker",
            @"MobileSubstrate", @"cycript", @"frida", @"SSLKillSwitch",
            @"Shadow", @"FlyJB", @"ABypass", @"Liberty", @"UnSub",
            @"Choicy", @"HideJB", @"tweakloader", @"pspawn",
            @"rocketbootstrap", @"applist", @"PreferenceLoader",
            @"Cephei", @"Alderis", @"libcolorpicker",
            @"ellekit", @"systemhook", @"basebin",
            @"RootHide", @"Dopamine", @"KernBypass",
            @"Flex", @"TSProtect", @"xCon",
            @"LibertyLite", @"A-Bypass",
            @"RevealServer", @"FLEXing", @"FLEX",
        ];
    });
    return keywords;
}

static NSArray *dlopenTargets() {
    static NSArray *targets = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        targets = @[
            @"/usr/lib/libjailbreak.dylib",
            @"/usr/lib/libhooker.dylib",
            @"/usr/lib/libsubstitute.dylib",
            @"/usr/lib/libellekit.dylib",
            @"/usr/lib/librocketbootstrap.dylib",
            @"/usr/lib/substrate",
            @"/usr/lib/TweakInject.dylib",
            @"/usr/lib/tweakloader.dylib",
            @"/Library/MobileSubstrate/MobileSubstrate.dylib",
            @"/usr/lib/libcycript.dylib",
        ];
    });
    return targets;
}

static NSArray *jbObjCClasses() {
    static NSArray *classes = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        classes = @[
            @"FBSSystemService",
            @"LSApplicationWorkspace",
            @"SBSRelaunchAction",
        ];
    });
    return classes;
}

static NSArray *jbProcessNames() {
    static NSArray *procs = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        procs = @[
            @"jailbreakd", @"amfid", @"frida-server", @"cycript",
            @"SSHd", @"sshd", @"dropbear",
            @"substrated", @"substituted", @"Substrate",
            @"Dopamine", @"palera1n", @"trollstorehelper",
            @"launchd_jb", @"jb_launch_daemon",
            @"ellekit", @"hookerd",
        ];
    });
    return procs;
}

static NSSet *jbPortNumbers() {
    static NSSet *ports = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        ports = [NSSet setWithArray:@[
            @(22),      // SSH
            @(27042),   // Frida default
            @(27043),   // Frida alt
            @(6666),    // Cycript
            @(4444),    // Common reverse shell
            @(8022),    // Dropbear SSH
            @(2222),    // Alt SSH
        ]];
    });
    return ports;
}


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY A: FILE SYSTEM HOOKS
// ═══════════════════════════════════════════════════════════════════════════════

static int (*orig_stat_kern)(const char *, struct stat *) = NULL;
static int replaced_stat_kern(const char *path, struct stat *buf) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return orig_stat_kern(path, buf);
}

static int (*orig_lstat_kern)(const char *, struct stat *) = NULL;
static int replaced_lstat_kern(const char *path, struct stat *buf) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return orig_lstat_kern(path, buf);
}

static int (*orig_stat_default)(const char *, struct stat *) = NULL;
static int replaced_stat_default(const char *path, struct stat *buf) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return orig_stat_default(path, buf);
}

static int (*orig_lstat_default)(const char *, struct stat *) = NULL;
static int replaced_lstat_default(const char *path, struct stat *buf) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return orig_lstat_default(path, buf);
}

static int (*orig_access_default)(const char *, int) = NULL;
static int replaced_access_default(const char *path, int mode) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return orig_access_default(path, mode);
}

static int (*orig_fstatat)(int, const char *, struct stat *, int) = NULL;
static int replaced_fstatat(int fd, const char *path, struct stat *buf, int flag) {
    if (gEnabled && gBypassFileChecks && path && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return orig_fstatat(fd, path, buf, flag);
}

typedef kern_return_t (*thread_suspend_t)(thread_act_t);
static thread_suspend_t orig_thread_suspend = NULL;
static kern_return_t replaced_thread_suspend(thread_act_t target_act) {
    if (gEnabled) {
        thread_act_t self = mach_thread_self();
        mach_port_deallocate(mach_task_self(), self);
        if (target_act != self) {
            return KERN_SUCCESS;
        }
    }
    return orig_thread_suspend(target_act);
}

%group FileSystemHooks

%hookf(int, stat, const char *path, struct stat *buf) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return %orig;
}

%hookf(int, lstat, const char *path, struct stat *buf) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return %orig;
}

%hookf(int, access, const char *path, int mode) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return %orig;
}

%hookf(int, open, const char *path, int flags, ...) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    va_list args;
    va_start(args, flags);
    mode_t mode = va_arg(args, int);
    va_end(args);
    return %orig(path, flags, mode);
}

%hookf(FILE *, fopen, const char *path, const char *mode) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(path)) {
        errno = ENOENT;
        return NULL;
    }
    return %orig;
}

%hookf(DIR *, opendir, const char *name) {
    if (gEnabled && gBypassFileChecks && isJailbreakPath(name)) {
        errno = ENOENT;
        return NULL;
    }
    return %orig;
}

%hookf(int, statfs, const char *path, struct statfs *buf) {
    int ret = %orig;
    if (gEnabled && gBypassRootFS && ret == 0 && path) {
        NSString *p = [NSString stringWithUTF8String:path];
        if ([p isEqualToString:@"/"] || [p hasPrefix:@"/private"]) {
            buf->f_flags |= MNT_RDONLY;
        }
    }
    return ret;
}

%hookf(int, rename, const char *oldpath, const char *newpath) {
    if (gEnabled && gBypassFileChecks) {
        if (isJailbreakPath(oldpath) || isJailbreakPath(newpath)) {
            errno = ENOENT;
            return -1;
        }
    }
    return %orig;
}

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY A (cont): NSFileManager Hooks
// ═══════════════════════════════════════════════════════════════════════════════

%group NSFileManagerHooks

%hook NSFileManager

- (BOOL)fileExistsAtPath:(NSString *)path {
    if (gEnabled && gBypassFileChecks && path) {
        for (NSString *jbPath in jbPaths()) {
            if ([path isEqualToString:jbPath] || [path hasPrefix:jbPath]) return NO;
        }
        NSString *lower = [path lowercaseString];
        if ([lower containsString:@"jbroot"] || [lower containsString:@"roothide"] ||
            [lower containsString:@"trollstore"] || [lower containsString:@"dopamine"] ||
            [lower containsString:@"substrate"] || [lower containsString:@"jailbreak"]) {
            return NO;
        }
    }
    return %orig;
}

- (BOOL)fileExistsAtPath:(NSString *)path isDirectory:(BOOL *)isDirectory {
    if (gEnabled && gBypassFileChecks && path) {
        for (NSString *jbPath in jbPaths()) {
            if ([path isEqualToString:jbPath] || [path hasPrefix:jbPath]) return NO;
        }
    }
    return %orig;
}

- (BOOL)isReadableFileAtPath:(NSString *)path {
    if (gEnabled && gBypassFileChecks && path) {
        for (NSString *jbPath in jbPaths()) {
            if ([path isEqualToString:jbPath] || [path hasPrefix:jbPath]) return NO;
        }
    }
    return %orig;
}

- (BOOL)isWritableFileAtPath:(NSString *)path {
    if (gEnabled && gBypassFileChecks && path) {
        for (NSString *jbPath in jbPaths()) {
            if ([path isEqualToString:jbPath] || [path hasPrefix:jbPath]) return NO;
        }
        if ([path isEqualToString:@"/"] || [path isEqualToString:@"/private"] ||
            [path isEqualToString:@"/private/var"] || [path hasPrefix:@"/private/jb"]) {
            if (gBypassRootFS) return NO;
        }
    }
    return %orig;
}

- (NSArray *)contentsOfDirectoryAtPath:(NSString *)path error:(NSError **)error {
    NSArray *contents = %orig;
    if (gEnabled && gBypassFileChecks && contents) {
        NSMutableArray *filtered = [NSMutableArray array];
        for (NSString *item in contents) {
            NSString *lower = [item lowercaseString];
            BOOL isJB = NO;
            NSArray *filterKeywords = @[
                @"substrate", @"cydia", @"jailbreak", @"tweakinject",
                @"substitute", @"libhooker", @"ellekit", @"shadow",
                @"abypass", @"liberty", @"kernbypass", @"flex",
                @"flyj", @"choicy", @"unsub", @"roothide",
                @"dopamine", @"trollstore", @".installed_",
                @"rocketbootstrap", @"cephei", @"alderis",
                @"frida", @"cycript", @"sslkill",
            ];
            for (NSString *kw in filterKeywords) {
                if ([lower containsString:kw]) { isJB = YES; break; }
            }
            if (!isJB) [filtered addObject:item];
        }
        return [filtered copy];
    }
    return contents;
}

- (BOOL)createFileAtPath:(NSString *)path contents:(NSData *)data attributes:(NSDictionary *)attr {
    if (gEnabled && gBypassRootFS && path) {
        if ([path hasPrefix:@"/private/jb_probe"] || [path hasPrefix:@"/jb_probe"] ||
            [path hasPrefix:@"/."] || [path hasPrefix:@"/private/."]) {
            return NO;
        }
    }
    return %orig;
}

- (NSDictionary *)attributesOfFileSystemForPath:(NSString *)path error:(NSError **)error {
    NSDictionary *attrs = %orig;
    if (gEnabled && gBypassRootFS && path && attrs) {
        NSString *p = path;
        if ([p isEqualToString:@"/"] || [p hasPrefix:@"/private"]) {
            NSMutableDictionary *clean = [attrs mutableCopy];
            [clean setObject:@(YES) forKey:@"NSFileSystemFreeSize"];
            return [clean copy];
        }
    }
    return attrs;
}

%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY B: URL SCHEME HOOKS
// ═══════════════════════════════════════════════════════════════════════════════

%group URLSchemeHooks

%hook UIApplication

- (BOOL)canOpenURL:(NSURL *)url {
    if (gEnabled && gBypassURLSchemes && url) {
        NSString *urlStr = [url absoluteString];
        for (NSString *scheme in jbURLSchemes()) {
            if ([urlStr hasPrefix:scheme]) return NO;
        }
        NSString *scheme = [url scheme];
        if (scheme) {
            NSString *lower = [scheme lowercaseString];
            NSArray *blocked = @[
                @"cydia", @"sileo", @"zbra", @"filza", @"activator",
                @"undecimus", @"trollstore", @"ts",
                @"flex", @"flex3", @"flexapp",
            ];
            for (NSString *b in blocked) {
                if ([lower isEqualToString:b]) return NO;
            }
        }
    }
    return %orig;
}

- (void)openURL:(NSURL *)url options:(NSDictionary *)options completionHandler:(void (^)(BOOL))completion {
    if (gEnabled && gBypassURLSchemes && url) {
        NSString *scheme = [[url scheme] lowercaseString];
        NSArray *blocked = @[@"cydia", @"sileo", @"zbra", @"filza", @"trollstore", @"ts", @"flex"];
        for (NSString *b in blocked) {
            if ([scheme isEqualToString:b]) {
                if (completion) completion(NO);
                return;
            }
        }
    }
    %orig;
}

%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY C: DYLD IMAGE HOOKS
// ═══════════════════════════════════════════════════════════════════════════════

%group DyldHooks

static uint32_t (*orig_dyld_image_count)(void);
static const char* (*orig_dyld_get_image_name)(uint32_t);
static const struct mach_header* (*orig_dyld_get_image_header)(uint32_t);
static intptr_t (*orig_dyld_get_image_vmaddr_slide)(uint32_t);

static NSMutableIndexSet *hiddenImageIndices = nil;
static uint32_t cachedVisibleCount = 0;
static BOOL dyldCacheDirty = YES;

static void rebuildDyldCache() {
    if (!dyldCacheDirty) return;
    uint32_t realCount = orig_dyld_image_count();
    if (!hiddenImageIndices) hiddenImageIndices = [NSMutableIndexSet new];
    [hiddenImageIndices removeAllIndexes];
    
    for (uint32_t i = 0; i < realCount; i++) {
        const char *name = orig_dyld_get_image_name(i);
        if (name) {
            NSString *imageName = [NSString stringWithUTF8String:name];
            for (NSString *keyword in jbDylibKeywords()) {
                if ([imageName containsString:keyword]) {
                    [hiddenImageIndices addIndex:i];
                    break;
                }
            }
        }
    }
    cachedVisibleCount = realCount - (uint32_t)[hiddenImageIndices count];
    dyldCacheDirty = NO;
}

static uint32_t mapVisibleToReal(uint32_t visibleIdx) {
    uint32_t realCount = orig_dyld_image_count();
    uint32_t v = 0;
    for (uint32_t i = 0; i < realCount; i++) {
        if (![hiddenImageIndices containsIndex:i]) {
            if (v == visibleIdx) return i;
            v++;
        }
    }
    return visibleIdx;
}

static uint32_t replaced_dyld_image_count(void) {
    if (!(gEnabled && gBypassDyld)) return orig_dyld_image_count();
    rebuildDyldCache();
    return cachedVisibleCount;
}

static const char* replaced_dyld_get_image_name(uint32_t index) {
    if (!(gEnabled && gBypassDyld)) return orig_dyld_get_image_name(index);
    rebuildDyldCache();
    return orig_dyld_get_image_name(mapVisibleToReal(index));
}

static const struct mach_header* replaced_dyld_get_image_header(uint32_t index) {
    if (!(gEnabled && gBypassDyld)) return orig_dyld_get_image_header(index);
    rebuildDyldCache();
    return orig_dyld_get_image_header(mapVisibleToReal(index));
}

static intptr_t replaced_dyld_get_image_vmaddr_slide(uint32_t index) {
    if (!(gEnabled && gBypassDyld)) return orig_dyld_get_image_vmaddr_slide(index);
    rebuildDyldCache();
    return orig_dyld_get_image_vmaddr_slide(mapVisibleToReal(index));
}

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY D: DLOPEN / DLSYM / DLADDR + ObjC Runtime
// ═══════════════════════════════════════════════════════════════════════════════

%group DlopenHooks

%hookf(void *, dlopen, const char *path, int mode) {
    if (gEnabled && gBypassDlopen && path) {
        NSString *p = [NSString stringWithUTF8String:path];
        for (NSString *target in dlopenTargets()) {
            if ([p isEqualToString:target]) return NULL;
        }
        if (isJailbreakPath(path)) return NULL;
    }
    return %orig;
}

%hookf(int, dladdr, const void *addr, Dl_info *info) {
    int result = %orig;
    if (gEnabled && gBypassDlopen && result != 0 && info && info->dli_fname) {
        if (isJailbreakPath(info->dli_fname)) {
            info->dli_fname = "/usr/lib/libSystem.B.dylib";
            info->dli_sname = NULL;
            info->dli_saddr = NULL;
        }
    }
    return result;
}

%end

%group ObjCRuntimeHooks

%hookf(Class, objc_getClass, const char *name) {
    if (gEnabled && gBypassObjCRuntime && name) {
        NSString *className = [NSString stringWithUTF8String:name];
        if (isJailbreakKeyword(className)) return nil;
    }
    return %orig;
}

%hookf(Class, NSClassFromString, NSString *name) {
    if (gEnabled && gBypassObjCRuntime && name) {
        if (isJailbreakKeyword(name)) return nil;
    }
    return %orig;
}

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY E: SANDBOX / ROOT / WRITE TESTS
// ═══════════════════════════════════════════════════════════════════════════════

static pid_t (*orig_fork)(void) = NULL;
static pid_t replaced_fork(void) {
    if (gEnabled && gBypassSandbox) { errno = ENOSYS; return -1; }
    return orig_fork();
}

static int (*orig_system)(const char *) = NULL;
static int replaced_system(const char *command) {
    if (gEnabled && gBypassSandbox) { errno = ENOSYS; return -1; }
    return orig_system(command);
}

static FILE *(*orig_popen)(const char *, const char *) = NULL;
static FILE *replaced_popen(const char *command, const char *type) {
    if (gEnabled && gBypassSandbox) { errno = ENOSYS; return NULL; }
    return orig_popen(command, type);
}

%group SandboxHooks

%hookf(int, posix_spawn, pid_t *pid, const char *path, void *file_actions, void *attrp, char *const argv[], char *const envp[]) {
    if (gEnabled && gBypassSandbox && path && isJailbreakPath(path)) {
        errno = ENOENT;
        return -1;
    }
    return %orig;
}

%end

%group RootHooks

%hookf(uid_t, getuid) {
    if (gEnabled && gBypassSandbox) {
        uid_t uid = %orig;
        if (uid == 0) return 501;
    }
    return %orig;
}

%hookf(uid_t, geteuid) {
    if (gEnabled && gBypassSandbox) {
        uid_t uid = %orig;
        if (uid == 0) return 501;
    }
    return %orig;
}

%hookf(gid_t, getgid) {
    if (gEnabled && gBypassSandbox) {
        gid_t gid = %orig;
        if (gid == 0) return 501;
    }
    return %orig;
}

%hookf(gid_t, getegid) {
    if (gEnabled && gBypassSandbox) {
        gid_t gid = %orig;
        if (gid == 0) return 501;
    }
    return %orig;
}

%end

%group RootFSHooks

%hook NSString

- (BOOL)writeToFile:(NSString *)path atomically:(BOOL)useAuxiliaryFile encoding:(NSStringEncoding)enc error:(NSError **)error {
    if (gEnabled && gBypassRootFS && path) {
        if ([path hasPrefix:@"/private/jb_probe"] || [path hasPrefix:@"/private/."] ||
            [path hasPrefix:@"/."] || [path isEqualToString:@"/jb_probe.txt"]) {
            if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain code:513 userInfo:nil];
            return NO;
        }
    }
    return %orig;
}

%end

%hook NSData

- (BOOL)writeToFile:(NSString *)path atomically:(BOOL)useAuxiliaryFile {
    if (gEnabled && gBypassRootFS && path) {
        if ([path hasPrefix:@"/private/jb_probe"] || [path hasPrefix:@"/private/."] ||
            [path hasPrefix:@"/."] || [path isEqualToString:@"/jb_probe.txt"]) {
            return NO;
        }
    }
    return %orig;
}

- (BOOL)writeToFile:(NSString *)path options:(NSDataWritingOptions)writeOptionsMask error:(NSError **)errorPtr {
    if (gEnabled && gBypassRootFS && path) {
        if ([path hasPrefix:@"/private/jb_probe"] || [path hasPrefix:@"/private/."] ||
            [path hasPrefix:@"/."] || [path isEqualToString:@"/jb_probe.txt"]) {
            if (errorPtr) *errorPtr = [NSError errorWithDomain:NSCocoaErrorDomain code:513 userInfo:nil];
            return NO;
        }
    }
    return %orig;
}

%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY F: ANTI-DEBUG — sysctl + ptrace
// ═══════════════════════════════════════════════════════════════════════════════

%group SysctlHooks

%hookf(int, sysctl, int *name, u_int namelen, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    if (gEnabled && gBypassSysctl) {
        if (namelen == 4 && name[0] == CTL_KERN && name[1] == KERN_PROC &&
            name[2] == KERN_PROC_PID && name[3] == getpid()) {
            int ret = %orig;
            if (ret == 0 && oldp) {
                struct kinfo_proc *info = (struct kinfo_proc *)oldp;
                info->kp_proc.p_flag &= ~P_TRACED;
            }
            return ret;
        }
        if (namelen >= 3 && name[0] == CTL_KERN && name[1] == KERN_PROC &&
            name[2] == KERN_PROC_ALL && oldp) {
            int ret = %orig;
            if (ret == 0 && oldp && oldlenp) {
                size_t count = *oldlenp / sizeof(struct kinfo_proc);
                struct kinfo_proc *procs = (struct kinfo_proc *)oldp;
                NSMutableData *cleanData = [NSMutableData data];
                size_t cleanCount = 0;
                for (size_t i = 0; i < count; i++) {
                    NSString *pname = [NSString stringWithUTF8String:procs[i].kp_proc.p_comm];
                    BOOL hide = NO;
                    for (NSString *jbProc in jbProcessNames()) {
                        if ([pname containsString:jbProc]) { hide = YES; break; }
                    }
                    if (!hide) {
                        [cleanData appendBytes:&procs[i] length:sizeof(struct kinfo_proc)];
                        cleanCount++;
                    }
                }
                size_t newLen = cleanCount * sizeof(struct kinfo_proc);
                if (newLen <= *oldlenp) {
                    memcpy(oldp, cleanData.bytes, newLen);
                    *oldlenp = newLen;
                }
            }
            return ret;
        }
    }
    return %orig;
}

%end

static int (*orig_ptrace)(int, pid_t, caddr_t, int) = NULL;
static int replaced_ptrace(int request, pid_t pid, caddr_t addr, int data) {
    if (gEnabled && gBypassSysctl) {
        if (request == 31) return 0;
    }
    return orig_ptrace(request, pid, addr, data);
}


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY G: ENVIRONMENT VARIABLE HOOKS
// ═══════════════════════════════════════════════════════════════════════════════

%group EnvVarHooks

%hookf(char *, getenv, const char *name) {
    if (gEnabled && gBypassEnvVars && name) {
        if (strcmp(name, "DYLD_INSERT_LIBRARIES") == 0 ||
            strcmp(name, "_MSSafeMode") == 0 ||
            strcmp(name, "DYLD_LIBRARY_PATH") == 0 ||
            strcmp(name, "DYLD_FRAMEWORK_PATH") == 0 ||
            strcmp(name, "_SubstrateSafeMode") == 0 ||
            strcmp(name, "DYLD_PRINT_STATISTICS") == 0 ||
            strcmp(name, "DYLD_PRINT_OPTS") == 0 ||
            strcmp(name, "DYLD_PRINT_LIBRARIES") == 0 ||
            strcmp(name, "_SafeMode") == 0 ||
            strcmp(name, "SUBSTRATE_HOME") == 0) {
            return NULL;
        }
    }
    return %orig;
}

%end

%group ProcessInfoHooks

%hook NSProcessInfo

- (NSDictionary *)environment {
    if (gEnabled && gBypassEnvVars) {
        NSDictionary *env = %orig;
        NSMutableDictionary *filtered = [env mutableCopy];
        [filtered removeObjectForKey:@"DYLD_INSERT_LIBRARIES"];
        [filtered removeObjectForKey:@"_MSSafeMode"];
        [filtered removeObjectForKey:@"_SubstrateSafeMode"];
        [filtered removeObjectForKey:@"DYLD_LIBRARY_PATH"];
        [filtered removeObjectForKey:@"DYLD_FRAMEWORK_PATH"];
        [filtered removeObjectForKey:@"DYLD_PRINT_STATISTICS"];
        [filtered removeObjectForKey:@"DYLD_PRINT_LIBRARIES"];
        [filtered removeObjectForKey:@"_SafeMode"];
        [filtered removeObjectForKey:@"SUBSTRATE_HOME"];
        return [filtered copy];
    }
    return %orig;
}

%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY H: SYMLINK DETECTION HOOKS
// ═══════════════════════════════════════════════════════════════════════════════

%group SymlinkHooks

%hookf(ssize_t, readlink, const char *path, char *buf, size_t bufsize) {
    if (gEnabled && gBypassSymlinks && isJailbreakPath(path)) {
        errno = EINVAL;
        return -1;
    }
    ssize_t ret = %orig;
    if (gEnabled && gBypassSymlinks && ret > 0 && buf) {
        char tmp[ret + 1];
        memcpy(tmp, buf, ret);
        tmp[ret] = '\0';
        if (isJailbreakPath(tmp)) {
            errno = EINVAL;
            return -1;
        }
    }
    return ret;
}

%hookf(char *, realpath, const char *path, char *resolved_path) {
    if (gEnabled && gBypassSymlinks) {
        char *result = %orig;
        if (result && isJailbreakPath(result)) {
            if (path && !isJailbreakPath(path)) return result;
            errno = ENOENT;
            return NULL;
        }
        return result;
    }
    return %orig;
}

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY J: NETWORK / PORT DETECTION
//  Apps connect to localhost ports to detect SSH/Frida/Cycript
// ═══════════════════════════════════════════════════════════════════════════════

%group NetworkHooks

%hookf(int, connect, int sockfd, const struct sockaddr *addr, socklen_t addrlen) {
    if (gEnabled && gBypassNetwork && addr) {
        if (addr->sa_family == AF_INET) {
            struct sockaddr_in *addr_in = (struct sockaddr_in *)addr;
            uint16_t port = ntohs(addr_in->sin_port);
            uint32_t ip = ntohl(addr_in->sin_addr.s_addr);
            if (ip == INADDR_LOOPBACK || ip == 0) {
                if ([jbPortNumbers() containsObject:@(port)]) {
                    errno = ECONNREFUSED;
                    return -1;
                }
            }
        }
    }
    return %orig;
}

%hookf(int, bind, int sockfd, const struct sockaddr *addr, socklen_t addrlen) {
    if (gEnabled && gBypassNetwork && addr && addr->sa_family == AF_INET) {
        struct sockaddr_in *addr_in = (struct sockaddr_in *)addr;
        uint16_t port = ntohs(addr_in->sin_port);
        if ([jbPortNumbers() containsObject:@(port)]) {
            errno = EADDRINUSE;
            return -1;
        }
    }
    return %orig;
}

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY K: MACH KERNEL HOOKS
//  IOSurfaceRootUserClient, exception ports, task_info
// ═══════════════════════════════════════════════════════════════════════════════

static kern_return_t (*orig_host_get_special_port)(mach_port_t, int, int, mach_port_t *) = NULL;
static kern_return_t replaced_host_get_special_port(mach_port_t host, int node, int which, mach_port_t *port) {
    if (gEnabled && gBypassMachKernel && which == 4) {
        *port = MACH_PORT_NULL;
        return KERN_SUCCESS;
    }
    return orig_host_get_special_port(host, node, which, port);
}

// NOTE: task_get_exception_ports hook REMOVED — breaks ElleKit/Substitute hooking engine.
// ElleKit uses Mach exception ports for its own trampoline handling. Nullifying handlers
// causes stack overflow on ellekit_exc_port thread (EXC_BAD_ACCESS KERN_PROTECTION_FAILURE).
// This detection vector is rare and the risk of crashing outweighs the benefit.


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY K (cont): IOKit Hook — Block IOSurfaceRootUserClient lookup
// ═══════════════════════════════════════════════════════════════════════════════

static mach_port_t (*orig_IOServiceGetMatchingService)(mach_port_t mainPort, CFDictionaryRef matching) = NULL;
static mach_port_t replaced_IOServiceGetMatchingService(mach_port_t mainPort, CFDictionaryRef matching) {
    if (gEnabled && gBypassMachKernel && matching) {
        CFStringRef ioName = (CFStringRef)CFDictionaryGetValue(matching, CFSTR("IOProviderClass"));
        if (!ioName) ioName = (CFStringRef)CFDictionaryGetValue(matching, CFSTR("IOPropertyMatch"));
        if (ioName && CFGetTypeID(ioName) == CFStringGetTypeID()) {
            if (CFStringFind(ioName, CFSTR("IOSurfaceRootUserClient"), 0).location != kCFNotFound) {
                CFRelease(matching);
                return MACH_PORT_NULL;
            }
        }
    }
    return orig_IOServiceGetMatchingService(mainPort, matching);
}


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY L: SERVER-SIDE / INTEGRITY BYPASS
//  Intercept outgoing HTTP requests that send device/JB info to servers
//  Spoof device properties, clean request bodies, HTTP headers
// ═══════════════════════════════════════════════════════════════════════════════

static BOOL HideJB_isJBReport(NSData *bodyData) {
    if (!bodyData || bodyData.length == 0) return NO;
    NSString *bodyStr = [[NSString alloc] initWithData:bodyData encoding:NSUTF8StringEncoding];
    if (!bodyStr) return NO;
    NSString *lower = [bodyStr lowercaseString];
    return ([lower containsString:@"roc-j"] || [lower containsString:@"roc-c"] ||
            [lower containsString:@"j-2-3"] || [lower containsString:@"j-1"] ||
            [lower containsString:@"j-2-"] ||
            [lower containsString:@"jailbreak"] || [lower containsString:@"jailbroken"] ||
            [lower containsString:@"tamper"] || [lower containsString:@"integrity"]);
}

static NSData *HideJB_cleanHTTPBodyData(NSData *bodyData) {
    if (!bodyData) return nil;
    if (!HideJB_isJBReport(bodyData)) return nil;
    return [@"[]" dataUsingEncoding:NSUTF8StringEncoding];
}

%group ServerSideHooks

%hook NSMutableURLRequest

- (void)setHTTPBody:(NSData *)body {
    if (gEnabled && gBypassServerSide && body) {
        if (HideJB_isJBReport(body)) {
            %orig([@"[]" dataUsingEncoding:NSUTF8StringEncoding]);
            return;
        }
    }
    %orig;
}

- (void)setValue:(NSString *)value forHTTPHeaderField:(NSString *)field {
    if (gEnabled && gBypassServerSide && field && value) {
        NSString *fl = [field lowercaseString];
        if ([fl containsString:@"jailbr"] || [fl containsString:@"root"] ||
            [fl containsString:@"tamper"] || [fl containsString:@"integrity"] ||
            [fl containsString:@"device-status"] || [fl containsString:@"x-device-security"]) {
            NSString *vl = [value lowercaseString];
            if ([vl isEqualToString:@"true"] || [vl isEqualToString:@"1"] ||
                [vl isEqualToString:@"yes"] || [vl containsString:@"jailbr"] ||
                [vl containsString:@"compromised"] || [vl containsString:@"failed"]) {
                %orig(@"false", field);
                return;
            }
        }
    }
    %orig;
}

%end

%hook NSURLSession

- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)bodyData completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    if (gEnabled && gBypassServerSide && bodyData && HideJB_isJBReport(bodyData) && completionHandler) {
        NSHTTPURLResponse *fakeResp = [[NSHTTPURLResponse alloc] initWithURL:request.URL
            statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:@{@"Content-Type":@"application/json"}];
        NSData *fakeBody = [@"{\"id\":\"ok\"}" dataUsingEncoding:NSUTF8StringEncoding];
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            completionHandler(fakeBody, fakeResp, nil);
        });
        return %orig(request, [@"[]" dataUsingEncoding:NSUTF8StringEncoding], nil);
    }
    return %orig;
}

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    if (gEnabled && gBypassServerSide && request && completionHandler) {
        NSData *body = [request HTTPBody];
        if (body && HideJB_isJBReport(body)) {
            NSHTTPURLResponse *fakeResp = [[NSHTTPURLResponse alloc] initWithURL:request.URL
                statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:@{@"Content-Type":@"application/json"}];
            NSData *fakeBody = [@"{\"id\":\"ok\"}" dataUsingEncoding:NSUTF8StringEncoding];
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                completionHandler(fakeBody, fakeResp, nil);
            });
            return %orig(request, ^(NSData *d, NSURLResponse *r, NSError *e) {});
        }
    }
    return %orig;
}

%end

%hook UIDevice

- (NSString *)name {
    if (gEnabled && gBypassServerSide) {
        NSString *n = %orig;
        if (n && isJailbreakKeyword(n)) return @"iPhone";
    }
    return %orig;
}

%end

%hook NSProcessInfo

- (int)processIdentifier {
    if (gEnabled && gBypassServerSide) {
        int pid = %orig;
        if (pid <= 100) return 1337 + (pid % 500);
    }
    return %orig;
}

%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY M: STRING DETECTION HOOKS
// ═══════════════════════════════════════════════════════════════════════════════

%group StringHooks

%hook NSString

- (NSRange)rangeOfString:(NSString *)searchString {
    if (gEnabled && gBypassFileChecks && searchString) {
        if (isJailbreakKeyword(searchString)) return NSMakeRange(NSNotFound, 0);
    }
    return %orig;
}

- (NSRange)rangeOfString:(NSString *)searchString options:(NSStringCompareOptions)mask {
    if (gEnabled && gBypassFileChecks && searchString) {
        if (isJailbreakKeyword(searchString)) return NSMakeRange(NSNotFound, 0);
    }
    return %orig;
}

- (BOOL)containsString:(NSString *)str {
    if (gEnabled && gBypassFileChecks && str) {
        NSString *selfLower = [self lowercaseString];
        NSString *strLower = [str lowercaseString];
        if ([strLower isEqualToString:@"jailbreak"] || [strLower isEqualToString:@"jailbroken"] ||
            [strLower isEqualToString:@"cydia"] || [strLower isEqualToString:@"substrate"]) {
            if (![selfLower containsString:@"hidejb"]) {
                return NO;
            }
        }
    }
    return %orig;
}

%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY N: ANTI-TERMINATION
//  Block exit/abort/kill/_exit that apps use to self-terminate on JB detection
//  + BRK instruction trap handler (skip hardware breakpoints used as anti-tamper)
//  Learned from: My Etisalat app (RxeSwift BRK #1 anti-tamper, exit calls)
// ═══════════════════════════════════════════════════════════════════════════════

static void HideJB_brkSignalHandler(int sig, siginfo_t *info, void *ctx) {
    if (!gEnabled || !gBypassAntiTerm) {
        _exit(128 + sig);
        return;
    }
    ucontext_t *uc = (ucontext_t *)ctx;
    if (!uc) { _exit(128 + sig); return; }
#ifdef __arm64__
    _STRUCT_MCONTEXT *mc = uc->uc_mcontext;
    if (!mc) { _exit(128 + sig); return; }
    uint64_t pc = (uint64_t)__darwin_arm_thread_state64_get_pc(mc->__ss);
    uint32_t insn = 0;
    if (pc) {
        insn = *(uint32_t *)pc;
    }
    __darwin_arm_thread_state64_set_pc_fptr(mc->__ss, (void *)(pc + 4));
    mc->__ss.__x[0] = 0;
#endif
}

static void HideJB_installBRKHandler(void) {
    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_sigaction = HideJB_brkSignalHandler;
    sa.sa_flags = SA_SIGINFO | SA_RESTART;
    sigemptyset(&sa.sa_mask);
    sigaction(SIGTRAP, &sa, NULL);
    sigaction(SIGILL, &sa, NULL);
    sigaction(SIGBUS, &sa, NULL);
}

static int (*orig_sigaction)(int, const struct sigaction *, struct sigaction *) = NULL;
static int replaced_sigaction(int sig, const struct sigaction *act, struct sigaction *oact) {
    if (gEnabled && gBypassAntiTerm) {
        if (sig == SIGTRAP || sig == SIGILL || sig == SIGBUS) {
            if (oact) {
                struct sigaction current;
                orig_sigaction(sig, NULL, &current);
                *oact = current;
            }
            return 0;
        }
    }
    return orig_sigaction(sig, act, oact);
}

typedef void (*sig_t_fn)(int);
static sig_t_fn (*orig_signal)(int, sig_t_fn) = NULL;
static sig_t_fn replaced_signal(int sig, sig_t_fn handler) {
    if (gEnabled && gBypassAntiTerm) {
        if (sig == SIGTRAP || sig == SIGILL || sig == SIGBUS) {
            return (sig_t_fn)SIG_DFL;
        }
    }
    return orig_signal(sig, handler);
}

static void HideJB_haltThread(void) {
    while (1) { usleep(500000); }
    __builtin_unreachable();
}

static void (*orig_exit)(int) = NULL;
static void replaced_exit(int code) {
    if (gEnabled && gBypassAntiTerm) {
        HideJB_haltThread();
    }
    orig_exit(code);
}

static void (*orig__exit)(int) = NULL;
static void replaced__exit(int code) {
    if (gEnabled && gBypassAntiTerm) {
        HideJB_haltThread();
    }
    orig__exit(code);
}

static void (*orig_abort)(void) = NULL;
static void replaced_abort(void) {
    if (gEnabled && gBypassAntiTerm) {
        HideJB_haltThread();
    }
    orig_abort();
}

static int (*orig_kill)(int, int) = NULL;
static int replaced_kill(int pid, int sig) {
    if (gEnabled && gBypassAntiTerm) {
        if (pid == getpid() || pid == 0 || pid == -1) return 0;
        if (sig == 9 || sig == 15 || sig == 5 || sig == 6) return 0;
    }
    return orig_kill(pid, sig);
}

static int (*orig_pthread_kill)(int, int) = NULL;
static int replaced_pthread_kill(int thread, int sig) {
    if (gEnabled && gBypassAntiTerm) {
        if (sig == 5 || sig == 6 || sig == 9 || sig == 15) return 0;
    }
    return orig_pthread_kill(thread, sig);
}

%group AntiTermHooks

%hook UIApplication
- (void)terminateWithSuccess {
    if (gEnabled && gBypassAntiTerm) return;
    %orig;
}
%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CATEGORY O: JB DETECTION LIBRARIES
//  Hook common JB detection classes: JailMonkey (React Native),
//  JailbreakChecker, DTTJailbreakDetection, IOSSecuritySuite
//  + DigifiedSDK Swift JailbreakChecker (My Etisalat)
//  Learned from: Gig Sky (JailMonkey), My Etisalat (DigifiedSDK + JailbreakChecker)
// ═══════════════════════════════════════════════════════════════════════════════

static bool (*orig_DigifiedJBCheck)(void *) = NULL;
static bool replaced_DigifiedJBCheck(void *self) {
    if (gEnabled && gBypassJBLibs) return false;
    return orig_DigifiedJBCheck(self);
}

static bool gRxePatched = false;

static void HideJB_writeCode(uintptr_t addr, uint32_t *insns, size_t count) {
    vm_address_t page = addr & ~0x3FFF;
    kern_return_t kr = vm_protect(mach_task_self(), page, 0x4000, false,
                                  VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    if (kr != KERN_SUCCESS) return;
    for (size_t i = 0; i < count; i++) {
        ((uint32_t *)addr)[i] = insns[i];
    }
    sys_icache_invalidate((void *)addr, count * 4);
    vm_protect(mach_task_self(), page, 0x4000, false,
               VM_PROT_READ | VM_PROT_EXECUTE);
}

static void HideJB_patchRxeSwift(void) {
    if (gRxePatched) return;
    uint32_t imageCount = orig_dyld_image_count ? orig_dyld_image_count() : _dyld_image_count();
    for (uint32_t i = 0; i < imageCount; i++) {
        const char *name = orig_dyld_get_image_name ? orig_dyld_get_image_name(i) : _dyld_get_image_name(i);
        if (!name) continue;
        if (!strstr(name, "RxeSwift")) continue;
        
        const struct mach_header *header = orig_dyld_get_image_header ? orig_dyld_get_image_header(i) : _dyld_get_image_header(i);
        if (!header) continue;
        uintptr_t base = (uintptr_t)header;
        
        uint32_t mov0_ret[] = { 0x52800000, 0xD65F03C0 }; // MOV W0, #0; RET (return CLEAN)
        uint32_t nop_insn[] = { 0xD503201F }; // NOP
        
        HideJB_writeCode(base + 0xa9c0, mov0_ret, 2);
        HideJB_writeCode(base + 0x66540, mov0_ret, 2);
        HideJB_writeCode(base + 0x4d000, nop_insn, 1);
        
        uint32_t moduleSize = 0;
        if (header->magic == MH_MAGIC_64) {
            struct segment_command_64 *seg = (struct segment_command_64 *)((uintptr_t)header + sizeof(struct mach_header_64));
            for (uint32_t j = 0; j < header->ncmds; j++) {
                if (seg->cmd == LC_SEGMENT_64 && strcmp(seg->segname, "__TEXT") == 0) {
                    moduleSize = (uint32_t)seg->vmsize;
                    break;
                }
                seg = (struct segment_command_64 *)((uintptr_t)seg + seg->cmdsize);
            }
        }
        if (moduleSize == 0) moduleSize = 8 * 1024 * 1024;
        
        for (uint32_t off = 0; off < moduleSize; off += 4) {
            @try {
                uint32_t *p = (uint32_t *)(base + off);
                if (*p == 0xD4200020) { // BRK #1
                    HideJB_writeCode(base + off, nop_insn, 1);
                }
            } @catch (NSException *e) {
                break;
            }
        }
        
        gRxePatched = true;
        break;
    }
}

static void HideJB_hookDigifiedSDK(void) {
    const char *symbols[] = {
        "$s11DigifiedSDK16JailbreakCheckerC5checkSbyF",
        "$s11DigifiedSDK16JailbreakCheckerC5checkSbyFTj",
        "$s11DigifiedSDK16JailbreakCheckerC5checkSbyFTq",
        NULL
    };
    for (int i = 0; symbols[i] != NULL; i++) {
        void *ptr = dlsym(RTLD_DEFAULT, symbols[i]);
        if (ptr) {
            MSHookFunction(ptr, (void *)replaced_DigifiedJBCheck, (void **)&orig_DigifiedJBCheck);
            break;
        }
    }
}

%group JBLibsHooks

%hook JailMonkey
- (BOOL)isJailBroken       { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
- (BOOL)isDebugged          { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
- (BOOL)canViolateSandbox   { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
- (BOOL)canFork             { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
- (BOOL)checkSymlinks       { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
- (BOOL)canMockLocation     { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
%end

%hook JailbreakChecker
+ (BOOL)isJailbroken        { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
+ (BOOL)isJailBroken        { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
+ (BOOL)isDeviceJailbroken  { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
- (BOOL)isJailbroken        { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
- (BOOL)isJailBroken        { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
%end

%hook DTTJailbreakDetection
+ (BOOL)isJailbroken        { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
%end

%hook JMJailbreakManager
+ (BOOL)isJailbroken        { return (gEnabled && gBypassJBLibs) ? NO : %orig; }
%end

%end


// ═══════════════════════════════════════════════════════════════════════════════
//  CONSTRUCTOR — Initialize all hooks
// ═══════════════════════════════════════════════════════════════════════════════

%ctor {
    @autoreleasepool {
        %init(FileSystemHooks);
        %init(NSFileManagerHooks);
        %init(URLSchemeHooks);
        %init(SandboxHooks);
        %init(RootHooks);
        %init(RootFSHooks);
        %init(SysctlHooks);
        %init(EnvVarHooks);
        %init(ProcessInfoHooks);
        %init(DlopenHooks);
        %init(ObjCRuntimeHooks);
        %init(SymlinkHooks);
        %init(NetworkHooks);
        %init(ServerSideHooks);
        %init(StringHooks);
        %init(AntiTermHooks);
        HideJB_installBRKHandler();
        
        Class jailMonkeyClass = objc_getClass("JailMonkey");
        Class jailbreakCheckerClass = objc_getClass("JailbreakChecker");
        Class dttClass = objc_getClass("DTTJailbreakDetection");
        Class jmClass = objc_getClass("JMJailbreakManager");
        if (jailMonkeyClass || jailbreakCheckerClass || dttClass || jmClass) {
            %init(JBLibsHooks);
        }
        HideJB_hookDigifiedSDK();
        
        MSHookFunction((void *)_dyld_image_count, (void *)replaced_dyld_image_count, (void **)&orig_dyld_image_count);
        MSHookFunction((void *)_dyld_get_image_name, (void *)replaced_dyld_get_image_name, (void **)&orig_dyld_get_image_name);
        MSHookFunction((void *)_dyld_get_image_header, (void *)replaced_dyld_get_image_header, (void **)&orig_dyld_get_image_header);
        MSHookFunction((void *)_dyld_get_image_vmaddr_slide, (void *)replaced_dyld_get_image_vmaddr_slide, (void **)&orig_dyld_get_image_vmaddr_slide);
        
        void *kernelLib = dlopen("libsystem_kernel.dylib", RTLD_NOLOAD);
        if (kernelLib) {
            void *statKern = dlsym(kernelLib, "stat");
            if (statKern) MSHookFunction(statKern, (void *)replaced_stat_kern, (void **)&orig_stat_kern);
            void *lstatKern = dlsym(kernelLib, "lstat");
            if (lstatKern) MSHookFunction(lstatKern, (void *)replaced_lstat_kern, (void **)&orig_lstat_kern);
            void *fstatatPtr = dlsym(kernelLib, "fstatat");
            if (fstatatPtr) MSHookFunction(fstatatPtr, (void *)replaced_fstatat, (void **)&orig_fstatat);
        }
        if (kernelLib) {
            void *accessKern = dlsym(kernelLib, "access");
            if (accessKern) MSHookFunction(accessKern, (void *)replaced_access_default, (void **)&orig_access_default);
        } else {
            void *accessDefault = dlsym(RTLD_DEFAULT, "access");
            if (accessDefault) MSHookFunction(accessDefault, (void *)replaced_access_default, (void **)&orig_access_default);
        }
        
        void *cLib = dlopen("libsystem_c.dylib", RTLD_NOLOAD);
        
        void *threadSuspendPtr = kernelLib ? dlsym(kernelLib, "thread_suspend") : dlsym(RTLD_DEFAULT, "thread_suspend");
        if (threadSuspendPtr) MSHookFunction(threadSuspendPtr, (void *)replaced_thread_suspend, (void **)&orig_thread_suspend);
        
        void *forkPtr = cLib ? dlsym(cLib, "fork") : dlsym(RTLD_DEFAULT, "fork");
        if (forkPtr) MSHookFunction(forkPtr, (void *)replaced_fork, (void **)&orig_fork);
        void *systemPtr = cLib ? dlsym(cLib, "system") : dlsym(RTLD_DEFAULT, "system");
        if (systemPtr) MSHookFunction(systemPtr, (void *)replaced_system, (void **)&orig_system);
        void *popenPtr = cLib ? dlsym(cLib, "popen") : dlsym(RTLD_DEFAULT, "popen");
        if (popenPtr) MSHookFunction(popenPtr, (void *)replaced_popen, (void **)&orig_popen);
        
        void *ptracePtr = dlsym(RTLD_DEFAULT, "ptrace");
        if (ptracePtr) MSHookFunction(ptracePtr, (void *)replaced_ptrace, (void **)&orig_ptrace);
        
        void *ioServicePtr = dlsym(RTLD_DEFAULT, "IOServiceGetMatchingService");
        if (ioServicePtr) MSHookFunction(ioServicePtr, (void *)replaced_IOServiceGetMatchingService, (void **)&orig_IOServiceGetMatchingService);
        
        void *hgspPtr = dlsym(RTLD_DEFAULT, "host_get_special_port");
        if (hgspPtr) MSHookFunction(hgspPtr, (void *)replaced_host_get_special_port, (void **)&orig_host_get_special_port);
        
        void *exitPtr = dlsym(RTLD_DEFAULT, "exit");
        if (exitPtr) MSHookFunction(exitPtr, (void *)replaced_exit, (void **)&orig_exit);
        void *_exitPtr = dlsym(RTLD_DEFAULT, "_exit");
        if (_exitPtr) MSHookFunction(_exitPtr, (void *)replaced__exit, (void **)&orig__exit);
        void *abortPtr = dlsym(RTLD_DEFAULT, "abort");
        if (abortPtr) MSHookFunction(abortPtr, (void *)replaced_abort, (void **)&orig_abort);
        void *killPtr = dlsym(RTLD_DEFAULT, "kill");
        if (killPtr) MSHookFunction(killPtr, (void *)replaced_kill, (void **)&orig_kill);
        void *pthreadKillPtr = dlsym(RTLD_DEFAULT, "pthread_kill");
        if (pthreadKillPtr) MSHookFunction(pthreadKillPtr, (void *)replaced_pthread_kill, (void **)&orig_pthread_kill);
        void *sigactionPtr = dlsym(RTLD_DEFAULT, "sigaction");
        if (sigactionPtr) MSHookFunction(sigactionPtr, (void *)replaced_sigaction, (void **)&orig_sigaction);
        void *signalPtr = dlsym(RTLD_DEFAULT, "signal");
        if (signalPtr) MSHookFunction(signalPtr, (void *)replaced_signal, (void **)&orig_signal);
        
        HideJB_patchRxeSwift();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            HideJB_patchRxeSwift();
        });
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            HideJB_patchRxeSwift();
            HideJB_showPanel();
        });
    }
}
