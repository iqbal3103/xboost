#import "XBoostPrefsRootListController.h"
#import <Preferences/PSSpecifier.h>
#import <UIKit/UIKit.h>
#import <mach/mach.h>
#import <spawn.h>
#import <sys/wait.h>
#import <rootless.h>

extern char **environ;

static NSString * const kXBoostDomain = @"com.iqbal.xboost";
static CFStringRef const kXBoostReloadNotification = CFSTR("com.iqbal.xboost/ReloadPrefs");

@implementation XBoostPrefsRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:kXBoostDomain];
    id value = [defaults objectForKey:[specifier propertyForKey:@"key"]];
    if (!value) {
        return [specifier propertyForKey:@"default"];
    }
    return value;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (key) {
        NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:kXBoostDomain];
        [defaults setObject:value forKey:key];
        [defaults synchronize];

        CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, (__bridge CFStringRef)kXBoostDomain);
        CFPreferencesAppSynchronize((__bridge CFStringRef)kXBoostDomain);
    }

    CFNotificationCenterPostNotification(
        CFNotificationCenterGetDarwinNotifyCenter(),
        kXBoostReloadNotification,
        NULL,
        NULL,
        YES
    );
}

- (void)respringAction {
    pid_t pid;
    const char *sbreloadPath = ROOT_PATH("/usr/bin/sbreload");
    const char *sbreloadArgs[] = { "sbreload", NULL };

    int status = posix_spawn(&pid, sbreloadPath, NULL, NULL, (char *const *)sbreloadArgs, environ);
    if (status == 0) {
        int waitStatus = 0;
        waitpid(pid, &waitStatus, 0);
        if (WIFEXITED(waitStatus) && WEXITSTATUS(waitStatus) == 0) {
            return;
        }
    }

    const char *killallPath = ROOT_PATH("/usr/bin/killall");
    const char *killallArgs[] = { "killall", "-9", "SpringBoard", NULL };
    posix_spawn(&pid, killallPath, NULL, NULL, (char *const *)killallArgs, environ);
}

- (void)checkRamAction {
    mach_port_t hostPort = mach_host_self();
    vm_size_t pageSize = 0;
    host_page_size(hostPort, &pageSize);

    vm_statistics64_data_t vmStat;
    mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;
    NSString *message;

    if (host_statistics64(hostPort, HOST_VM_INFO64, (host_info64_t)&vmStat, &count) == KERN_SUCCESS) {
        double toMB = (double)pageSize / (1024.0 * 1024.0);
        double freeMB = (double)(vmStat.free_count + vmStat.inactive_count) * toMB;
        double activeMB = (double)vmStat.active_count * toMB;
        double wiredMB = (double)vmStat.wire_count * toMB;
        double totalMB = (double)[NSProcessInfo processInfo].physicalMemory / (1024.0 * 1024.0);

        message = [NSString stringWithFormat:
            @"Total RAM: %.0f MB\nTersedia (Free+Inactive): %.0f MB\nAktif: %.0f MB\nSistem (Wired): %.0f MB\n\nTips: Jika RAM tersedia sering di bawah 250 MB, kurangi tweak berat atau tutup aplikasi di background.",
            totalMB, freeMB, activeMB, wiredMB];
    } else {
        message = @"Gagal membaca statistik RAM dari kernel.";
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Status RAM iPhone X"
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)resetAction {
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:kXBoostDomain];
    [defaults removePersistentDomainForName:kXBoostDomain];
    [defaults synchronize];

    NSFileManager *fm = [NSFileManager defaultManager];
    [fm removeItemAtPath:ROOT_PATH_NS(@"/var/mobile/Library/Preferences/com.iqbal.xboost.plist") error:nil];
    [fm removeItemAtPath:@"/var/mobile/Library/Preferences/com.iqbal.xboost.plist" error:nil];
    CFPreferencesAppSynchronize((__bridge CFStringRef)kXBoostDomain);

    CFNotificationCenterPostNotification(
        CFNotificationCenterGetDarwinNotifyCenter(),
        kXBoostReloadNotification,
        NULL,
        NULL,
        YES
    );

    [self reloadSpecifiers];
}

@end
