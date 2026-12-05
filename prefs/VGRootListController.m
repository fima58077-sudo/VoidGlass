#import <Preferences/PSListController.h>
#import <spawn.h>
#import <rootless.h>

@interface VGRootListController : PSListController
@end

@implementation VGRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (void)respring {
    pid_t pid;
    const char *args[] = { "sbreload", NULL };
    posix_spawn(&pid, ROOT_PATH("/usr/bin/sbreload"), NULL, NULL,
                (char *const *)args, NULL);
}

@end
