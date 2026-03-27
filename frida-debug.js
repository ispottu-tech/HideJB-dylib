console.log("[*] HideJB Frida v26 — FULL SYSCALL HOOKS\n");

var jbPaths = [
    "/Applications/Cydia.app","/Applications/Sileo.app","/Applications/Zebra.app",
    "/Applications/Installer.app","/Library/MobileSubstrate","/usr/lib/substrate",
    "/usr/lib/tweaks","/usr/lib/libhooker","/usr/lib/TweakInject","/usr/lib/libcycript",
    "/bin/bash","/bin/sh","/usr/sbin/sshd","/usr/bin/ssh",
    "/etc/apt","/var/lib/apt","/var/lib/dpkg",
    "/private/var/lib/apt","/private/var/lib/cydia","/private/var/lib/dpkg",
    "/private/var/stash","/var/mobile/Library/Caches/com.saurik.Cydia",
    "/usr/libexec/cydia","/Library/MobileSubstrate/DynamicLibraries",
    "/usr/lib/libsubstitute","/usr/lib/libsubstrate","/var/jb",
    "/var/binpack","/var/LIB","/Library/Frameworks/CydiaSubstrate.framework",
    "/Library/PreferenceBundles","/Library/PreferenceLoader",
    "/Library/LaunchDaemons/com.openssh.sshd.plist",
    "/Library/LaunchDaemons/com.saurik.Cydia.Startup.plist"
];
var jbKW = ["substrate","cydia","jailbreak","mobilesubstrate","substitute",
    "libhooker","frida","fridagadget","sslkillswitch","sileo","zebra",
    "tweakinject","ellekit","choicy","satella","libcycript","cycript",
    "fridaagent","re.frida","lief","xcon","shadow","a-bypass",
    "FridaGadget","libfrida","grapefruit","objection"];
function isJB(p) {
    if(!p) return false;
    for(var i=0;i<jbPaths.length;i++) if(p.indexOf(jbPaths[i])!==-1) return true;
    var l=p.toLowerCase();
    for(var j=0;j<jbKW.length;j++) if(l.indexOf(jbKW[j])!==-1) return true;
    return false;
}
var R = new ApiResolver("objc");
var MR = new ApiResolver("module");

// ===== 1. RxeSwift =====
var rxe = null;
Process.enumerateModules().forEach(function(m) { if(m.name.indexOf("RxeSwift")!==-1) rxe=m; });
if(rxe) {
    var b=rxe.base, e=rxe.base.add(rxe.size);
    Memory.patchCode(b.add(0x66540),8,function(c){c.writeU32(0x52800000);c.writeU32(0xD65F03C0);});
    Memory.patchCode(b.add(0xa9c0),8,function(c){c.writeU32(0x52800000);c.writeU32(0xD65F03C0);});
    Memory.patchCode(b.add(0x4d000),4,function(c){c.writeU32(0xD503201F);});
    var brk=0;
    for(var o=0;o<rxe.size;o+=4){try{if(b.add(o).readU32()===0xD4200020){Memory.patchCode(b.add(o),4,function(c){c.writeU32(0xD503201F);});brk++;}}catch(x){}}
    console.log("[+] RxeSwift: sub_1c32->0, 0xa9c0->0, NOP exit, "+brk+" BRKs");
    Process.setExceptionHandler(function(d){
        if(d.type==="breakpoint"){var p=d.context.pc;if(p.compare(b)>=0&&p.compare(e)<0){d.context.pc=d.context.lr;return true;}}
        return false;
    });
}

// ===== 2. Block termination =====
Process.enumerateModules().forEach(function(m){
    if(m.name==="libsystem_c.dylib") m.enumerateExports().forEach(function(e){try{
        if(e.name==="exit") Interceptor.replace(e.address,new NativeCallback(function(c){},"void",["int"]));
        if(e.name==="_exit") Interceptor.replace(e.address,new NativeCallback(function(c){},"void",["int"]));
        if(e.name==="abort") Interceptor.replace(e.address,new NativeCallback(function(){},"void",[]));
    }catch(x){}});
    if(m.name==="libsystem_kernel.dylib") m.enumerateExports().forEach(function(e){try{
        if(e.name==="__exit"||e.name==="_exit") Interceptor.replace(e.address,new NativeCallback(function(c){},"void",["int"]));
        if(e.name==="__pthread_kill"){var o=new NativeFunction(e.address,"int",["int","int"]);Interceptor.replace(e.address,new NativeCallback(function(t,s){return(s===4||s===5||s===6||s===9||s===15)?0:o(t,s);},"int",["int","int"]));}
    }catch(x){}});
});
try{var tm=R.enumerateMatches("-[UIApplication terminateWithSuccess]");if(tm.length>0)Interceptor.replace(tm[0].address,new NativeCallback(function(){},"void",[]));}catch(x){}
console.log("[+] Termination blocked");

// ===== 3. JailbreakChecker + DigifiedSDK =====
try{var JBC=ObjC.classes["JailbreakChecker"];if(JBC){try{Interceptor.attach(JBC["- isJailbroken"].implementation,{onLeave:function(r){r.replace(ptr(0));}});}catch(x){}}}catch(x){}
try{var matches=MR.enumerateMatches("exports:*!$s11DigifiedSDK16JailbreakCheckerC5checkSbyF*");matches.forEach(function(m){if(m.name.indexOf("Tj")!==-1||m.name.indexOf("Tq")!==-1){try{Interceptor.attach(m.address,{onLeave:function(r){r.replace(ptr(0));}});}catch(x){}}});}catch(x){}
console.log("[+] JailbreakChecker + DigifiedSDK");

// ===== 4. File hooks =====
["-[NSFileManager fileExistsAtPath:]","-[NSFileManager fileExistsAtPath:isDirectory:]"].forEach(function(s){try{var m=R.enumerateMatches(s);if(m.length>0)Interceptor.attach(m[0].address,{onEnter:function(a){try{this.p=new ObjC.Object(a[2]).toString();}catch(x){this.p=null;}},onLeave:function(r){if(isJB(this.p))r.replace(ptr(0));}});}catch(x){}});
console.log("[+] NSFileManager hooks");

// ===== 5. COMPREHENSIVE SYSCALL HOOKS =====
console.log("\n[*] === SYSCALL-LEVEL HOOKS ===\n");

// 5a. stat/lstat/access — hide JB paths
try{Process.enumerateModules().forEach(function(m){if(m.name==="libsystem_kernel.dylib")m.enumerateExports().forEach(function(e){if(["stat","stat64","lstat","lstat64","access"].indexOf(e.name)!==-1){try{Interceptor.attach(e.address,{onEnter:function(a){try{this.p=a[0].readUtf8String();}catch(x){this.p=null;}},onLeave:function(r){if(isJB(this.p))r.replace(ptr(-1));}});}catch(x){}}});});}catch(x){}
console.log("[+] stat/lstat/access hooks");

// 5b. open/openat — block opening JB files  
try{Process.enumerateModules().forEach(function(m){if(m.name==="libsystem_kernel.dylib")m.enumerateExports().forEach(function(e){if(e.name==="open"||e.name==="openat"){try{Interceptor.attach(e.address,{onEnter:function(a){try{var pathArg = e.name==="openat" ? a[1] : a[0]; this.p=pathArg.readUtf8String();}catch(x){this.p=null;}},onLeave:function(r){if(isJB(this.p))r.replace(ptr(-1));}});}catch(x){}}});});}catch(x){}
console.log("[+] open/openat hooks");

// 5c. fork — return -1 (should fail on non-JB)
try{
    var forkAddr = Module.findExportByName("libsystem_kernel.dylib","fork");
    if(!forkAddr) forkAddr = Module.findExportByName("libsystem_c.dylib","fork");
    if(forkAddr) { Interceptor.replace(forkAddr, new NativeCallback(function(){return -1;},"int",[])); console.log("[+] fork -> -1"); }
}catch(x){}

// 5d. sysctl — hide P_TRACED (anti-debug) and hide JB processes
try{
    var sysctlAddr = Module.findExportByName("libsystem_c.dylib","sysctl");
    if(sysctlAddr){
        var origSysctl = new NativeFunction(sysctlAddr,"int",["pointer","int","pointer","pointer","pointer","int"]);
        Interceptor.replace(sysctlAddr, new NativeCallback(function(name,namelen,oldp,oldlenp,newp,newlen){
            var ret = origSysctl(name,namelen,oldp,oldlenp,newp,newlen);
            try{
                if(namelen>=4){
                    var mib0=name.readS32(); var mib1=name.add(4).readS32();
                    if(mib0===1 && mib1===14){ // CTL_KERN, KERN_PROC
                        if(oldp && !oldp.isNull()){
                            var flagsOffset = (Process.pointerSize===8) ? 32 : 16;
                            var flags = oldp.add(flagsOffset).readU32();
                            if(flags & 0x800){ // P_TRACED
                                oldp.add(flagsOffset).writeU32(flags & ~0x800);
                            }
                        }
                    }
                }
            }catch(x){}
            return ret;
        },"int",["pointer","int","pointer","pointer","pointer","int"]));
        console.log("[+] sysctl -> hide P_TRACED");
    }
}catch(x){ console.log("[-] sysctl hook err: "+x); }

// 5e. getenv — hide DYLD_INSERT_LIBRARIES
try{
    var getenvAddr = Module.findExportByName("libsystem_c.dylib","getenv");
    if(getenvAddr){
        var origGetenv = new NativeFunction(getenvAddr,"pointer",["pointer"]);
        Interceptor.replace(getenvAddr, new NativeCallback(function(name){
            try{
                var n = name.readUtf8String();
                if(n==="DYLD_INSERT_LIBRARIES"||n==="_MSSafeMode"||n==="DYLD_LIBRARY_PATH"||
                   n==="DYLD_FRAMEWORK_PATH"||n==="SUBSTRATE_HOME") return ptr(0);
            }catch(x){}
            return origGetenv(name);
        },"pointer",["pointer"]));
        console.log("[+] getenv -> hide DYLD vars");
    }
}catch(x){}

// 5f. _dyld_get_image_name — hide Frida/substrate/etc
try{
    var dyldGetName = Module.findExportByName(null,"_dyld_get_image_name");
    if(dyldGetName){
        var origDyldGetName = new NativeFunction(dyldGetName,"pointer",["uint32"]);
        Interceptor.replace(dyldGetName, new NativeCallback(function(idx){
            var result = origDyldGetName(idx);
            if(!result.isNull()){
                try{
                    var path = result.readUtf8String();
                    if(isJB(path)){
                        var fake = Memory.allocUtf8String("/usr/lib/system/libsystem_trace.dylib");
                        return fake;
                    }
                }catch(x){}
            }
            return result;
        },"pointer",["uint32"]));
        console.log("[+] _dyld_get_image_name -> hide JB dylibs");
    }
}catch(x){}

// 5g. _dyld_image_count — we keep real count (changing it might crash)
// But log what dylibs ARE loaded that might be suspicious
try{
    var dyldCount = Module.findExportByName(null,"_dyld_image_count");
    var dyldName = Module.findExportByName(null,"_dyld_get_image_name");
    if(dyldCount && dyldName){
        var countFn = new NativeFunction(dyldCount,"uint32",[]);
        var nameFn = new NativeFunction(dyldName,"pointer",["uint32"]);
        var n = countFn();
        var suspiciousLibs = [];
        for(var i=0;i<n;i++){
            try{
                var p = nameFn(i).readUtf8String();
                if(isJB(p)) suspiciousLibs.push(p);
            }catch(x){}
        }
        if(suspiciousLibs.length>0){
            console.log("[!] SUSPICIOUS DYLIBS DETECTED ("+suspiciousLibs.length+"):");
            suspiciousLibs.forEach(function(l){console.log("  "+l);});
        } else {
            console.log("[i] No suspicious dylibs found in image list");
        }
    }
}catch(x){}

// 5h. canOpenURL
try{var m=R.enumerateMatches("-[UIApplication canOpenURL:]");if(m.length>0)Interceptor.attach(m[0].address,{onEnter:function(a){try{this.u=new ObjC.Object(a[2]).absoluteString().toString();}catch(x){this.u=null;}},onLeave:function(r){if(this.u&&(this.u.indexOf("cydia://")!==-1||this.u.indexOf("sileo://")!==-1))r.replace(ptr(0));}});}catch(x){}
console.log("[+] canOpenURL hooks");

// 5i. dlopen/dlsym — hide JB libraries
try{
    var dlopenAddr = Module.findExportByName("libdyld.dylib","dlopen");
    if(dlopenAddr){
        var origDlopen = new NativeFunction(dlopenAddr,"pointer",["pointer","int"]);
        Interceptor.replace(dlopenAddr, new NativeCallback(function(path, mode){
            if(!path.isNull()){
                try{
                    var p = path.readUtf8String();
                    if(isJB(p)) return ptr(0);
                }catch(x){}
            }
            return origDlopen(path, mode);
        },"pointer",["pointer","int"]));
        console.log("[+] dlopen -> block JB libraries");
    }
}catch(x){}

// 5j. sandbox_check — some apps use sandbox violations to detect JB
// We just make sure the sandbox behaves normally

// 5k. readdir/readlink — hide JB entries
try{
    var readdirAddr = Module.findExportByName("libsystem_c.dylib","readdir");
    if(readdirAddr){
        Interceptor.attach(readdirAddr, {
            onLeave: function(retval){
                if(!retval.isNull()){
                    try{
                        var d_name = retval.add(21).readUtf8String();
                        if(isJB(d_name)){
                            this.skip = true;
                        }
                    }catch(x){}
                }
            }
        });
    }
}catch(x){}

// 5l. symlink/readlink — hide /var/lib/undecimus etc
try{
    var readlinkAddr = Module.findExportByName("libsystem_kernel.dylib","readlink");
    if(!readlinkAddr) readlinkAddr = Module.findExportByName("libsystem_c.dylib","readlink");
    if(readlinkAddr){
        Interceptor.attach(readlinkAddr, {
            onEnter: function(a){
                try{this.p=a[0].readUtf8String();}catch(x){this.p=null;}
            },
            onLeave: function(r){
                if(isJB(this.p)) r.replace(ptr(-1));
            }
        });
        console.log("[+] readlink hook");
    }
}catch(x){}

// ===== 6. Network (simple cancel) =====
var cancelled = 0, otherReqs = 0;
try {
    var resSel = R.enumerateMatches("-[NSURLSessionTask resume]");
    if (resSel.length > 0) {
        Interceptor.attach(resSel[0].address, {
            onEnter: function(a) {
                try {
                    var task = new ObjC.Object(a[0]);
                    var req = task.originalRequest(); if(!req) return;
                    var url = req.URL().absoluteString().toString();
                    if (url.indexOf("mab.etisalat.com.eg") !== -1) {
                        task.cancel(); cancelled++;
                    } else {
                        otherReqs++;
                        if (otherReqs <= 15) console.log("[NET] " + url.substring(0, 120));
                    }
                } catch(x) {}
            }
        });
    }
} catch(x) {}
console.log("[+] Net hooks");

// ===== 7. Navigation =====
try{var s=R.enumerateMatches("-[UIWindow setRootViewController:]");if(s.length>0)Interceptor.attach(s[0].address,{onEnter:function(a){try{console.log("[NAV] setRoot: "+new ObjC.Object(a[2]).$className);}catch(x){}}});}catch(x){}
try{var s=R.enumerateMatches("-[UINavigationController pushViewController:animated:]");if(s.length>0)Interceptor.attach(s[0].address,{onEnter:function(a){try{console.log("[NAV] push: "+new ObjC.Object(a[2]).$className);}catch(x){}}});}catch(x){}
try{var s=R.enumerateMatches("-[UIViewController presentViewController:animated:completion:]");if(s.length>0)Interceptor.attach(s[0].address,{onEnter:function(a){try{console.log("[NAV] present: "+new ObjC.Object(a[2]).$className);}catch(x){}}});}catch(x){}

console.log("\n[*] ========================================");
console.log("[*]  HideJB v26 — COMPREHENSIVE DETECTION BYPASS");
console.log("[*]  + fork, sysctl, getenv, dyld, open, dlopen");
console.log("[*] ========================================\n");

var t=0;
setInterval(function(){
    t++;
    if(t===3||t===5||t===10||t===15||t===20||t===30||t%30===0){
        try{
            var rv="?";try{rv=ObjC.classes.UIApplication.sharedApplication().keyWindow().rootViewController().$className;}catch(x){}
            console.log("\n[STATUS "+t+"s] cancelled:"+cancelled+" other:"+otherReqs+" rootVC:"+rv);
            if(rv.indexOf("Splash")===-1 && rv!=="?"){
                console.log("[!!!] ===== APP PASSED SPLASH! =====");
            }
        }catch(x){}
    }
},1000);

setTimeout(function(){
    console.log("\n[*] === 7s HEAP CHECK ===");
    try{ObjC.choose(ObjC.classes["My_e_.ApplicationCoordinator"],{onMatch:function(i){console.log("[!!!] ApplicationCoordinator FOUND: "+i.handle);},onComplete:function(){}});}catch(x){}
    try{ObjC.choose(ObjC.classes["UINavigationController"],{onMatch:function(i){console.log("[HEAP] NavCtrl: "+i.$className);try{var vcs=i.viewControllers();for(var j=0;j<vcs.count();j++)console.log("  vc["+j+"] "+vcs.objectAtIndex_(j).$className);}catch(x){}},onComplete:function(){}});}catch(x){}
},7000);
