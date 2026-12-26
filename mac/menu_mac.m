// Fills the menu bar with AppKit. Blood's window library makes the bar with an app menu, Edit, View
// and Window, and handles Undo, Cut, Copy, Paste and Select All there; this adds the rest.
#include "mac.h"

#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#include <fcntl.h>
#include <unistd.h>

static int g_pipe[2] = {-1, -1};
static NSData *g_marks = nil;
// What was added to the menus, to take away when they are listed again, and files to open.
static NSMutableArray<NSMenuItem *> *g_added = nil;
static NSMutableArray<NSString *> *g_files = nil;

static bool open_pipe(void) {
    if (g_pipe[0] >= 0) return true;
    if (pipe(g_pipe) != 0) return false;
    for (int i = 0; i < 2; i++) {
        (void)fcntl(g_pipe[i], F_SETFL, O_NONBLOCK);
        (void)fcntl(g_pipe[i], F_SETFD, FD_CLOEXEC);
    }
    return true;
}

// No line has this number: it only wakes the app, which then asks what is new.
static void wake(void) {
    int32_t number = INT32_MAX;
    if (g_pipe[1] >= 0) (void)!write(g_pipe[1], &number, sizeof number);
}

static void open_urls(id self, SEL _cmd, NSApplication *app, NSArray<NSURL *> *urls) {
    (void)self; (void)_cmd; (void)app;
    for (NSURL *url in urls) if (url.isFileURL && url.path) [g_files addObject:url.path];
    wake();
}

void redcell_files_watch(void) {
    @autoreleasepool {
        if (g_files) return;
        g_files = [NSMutableArray array];
        (void)open_pipe();
        // Redcell has no windows to bring back, and looking for some delays a start with a file by five seconds.
        [NSUserDefaults.standardUserDefaults registerDefaults:@{@"ApplePersistenceIgnoreState": @YES, @"NSQuitAlwaysKeepsWindows": @NO}];
        // The window library has the app's delegate, which has nothing to say about files.
        Class library = NSClassFromString(@"UiAppDelegate");
        if (library) class_addMethod(library, @selector(application:openURLs:), (IMP)open_urls, "v@:@@");
    }
}

uint64_t redcell_file_next(uint8_t *out, uint64_t room) {
    @autoreleasepool {
        while (g_files.count > 0) {
            NSData *path = [g_files[0] dataUsingEncoding:NSUTF8StringEncoding];
            [g_files removeObjectAtIndex:0];
            if (!path || path.length == 0 || path.length > room) continue;
            memcpy(out, path.bytes, path.length);
            return path.length;
        }
        return 0;
    }
}

@interface RedcellMenu : NSObject <NSMenuItemValidation>
@end

@implementation RedcellMenu
- (void)choose:(NSMenuItem *)item {
    // Four bytes go in whole or not at all. The pipe is full only after thousands of unread choices.
    int32_t number = (int32_t)item.tag;
    (void)!write(g_pipe[1], &number, sizeof number);
}

- (BOOL)validateMenuItem:(NSMenuItem *)item {
    NSUInteger at = (NSUInteger)item.tag;
    uint8_t mark = at < g_marks.length ? ((const uint8_t *)g_marks.bytes)[at] : 0;
    item.state = (mark & 1) ? NSControlStateValueOn : NSControlStateValueOff;
    return (mark & 2) == 0;
}

- (void)observeValueForKeyPath:(NSString *)path ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    (void)path; (void)object; (void)change; (void)context;
    wake();
}
@end

static RedcellMenu *g_target = nil;

static NSMenu *menu_called(NSMenu *bar, NSString *title) {
    for (NSMenuItem *top in bar.itemArray) {
        if ([top.submenu.title isEqualToString:title]) return top.submenu;
    }
    NSMenuItem *top = [[NSMenuItem alloc] init];
    top.submenu = [[NSMenu alloc] initWithTitle:title];
    // View, Window and Help stay last.
    NSInteger at = bar.numberOfItems;
    if ([title isEqualToString:@"Help"]) {
        NSApp.helpMenu = top.submenu;
        [bar addItem:top];
        return top.submenu;
    }
    for (NSInteger i = 1; i < bar.numberOfItems; i++) {
        NSString *name = [bar itemAtIndex:i].submenu.title;
        bool early = [title isEqualToString:@"File"];
        if (early || [name isEqualToString:@"View"] || [name isEqualToString:@"Window"]) { at = i; break; }
    }
    [bar insertItem:top atIndex:at];
    return top.submenu;
}

static void add_divider(NSMenu *menu) {
    NSMenuItem *item = [NSMenuItem separatorItem];
    [menu addItem:item];
    [g_added addObject:item];
}

static void add_line(NSMenu *menu, NSArray<NSString *> *part) {
    NSString *keys = part.count > 3 ? part[3] : @"";
    NSRange dash = [keys rangeOfString:@"-"];
    NSString *key = dash.location == NSNotFound ? @"" : [keys substringFromIndex:dash.location + 1];
    NSString *held = dash.location == NSNotFound ? @"" : [keys substringToIndex:dash.location];
    NSMenuItem *item = [menu addItemWithTitle:part[2] action:@selector(choose:) keyEquivalent:key];
    NSEventModifierFlags flags = 0;
    if ([held containsString:@"C"]) flags |= NSEventModifierFlagCommand;
    if ([held containsString:@"S"]) flags |= NSEventModifierFlagShift;
    item.keyEquivalentModifierMask = flags;
    item.target = g_target;
    item.tag = part[1].integerValue;
    [g_added addObject:item];
}

// The window library names the app menu after its first window.
static void name_app_menu(NSMenu *menu) {
    for (NSMenuItem *item in menu.itemArray) {
        if (item.action == @selector(hide:)) item.title = @"Hide Redcell";
        if ([item.title hasPrefix:@"Quit "]) item.title = @"Quit Redcell";
    }
    if ([menu indexOfItemWithTitle:@"About Redcell"] >= 0) return;
    NSMenuItem *about = [[NSMenuItem alloc] initWithTitle:@"About Redcell" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
    about.target = NSApp;
    [menu insertItem:about atIndex:0];
    [menu insertItem:[NSMenuItem separatorItem] atIndex:1];
}

int32_t redcell_menu_install(const uint8_t *spec, uint64_t len) {
    @autoreleasepool {
        NSMenu *bar = NSApp.mainMenu;
        if (!NSThread.isMainThread || !bar || bar.numberOfItems == 0) return -1;
        NSString *text = [[NSString alloc] initWithBytes:spec length:(NSUInteger)len encoding:NSUTF8StringEncoding];
        if (!text || !open_pipe()) return -1;
        if (!g_target) {
            g_target = [[RedcellMenu alloc] init];
            [NSApp addObserver:g_target forKeyPath:@"effectiveAppearance" options:0 context:NULL];
            name_app_menu([bar itemAtIndex:0].submenu);
        }
        for (NSMenuItem *old in g_added) [old.menu removeItem:old];
        g_added = [NSMutableArray array];
        NSMenu *menu = nil;
        NSMutableArray<NSMenu *> *outer = [NSMutableArray array];
        for (NSString *line in [text componentsSeparatedByString:@"\n"]) {
            NSArray<NSString *> *part = [line componentsSeparatedByString:@"\t"];
            NSString *kind = part[0];
            if ([kind isEqualToString:@"M"] && part.count > 1) {
                menu = menu_called(bar, part[1]);
                // After what the window library put there.
                if (menu.numberOfItems > 0) add_divider(menu);
            } else if (!menu) {
                continue;
            } else if ([kind isEqualToString:@"-"]) {
                add_divider(menu);
            } else if ([kind isEqualToString:@"I"] && part.count > 2) {
                add_line(menu, part);
            } else if ([kind isEqualToString:@"S"] && part.count > 1) {
                NSMenuItem *item = [menu addItemWithTitle:part[1] action:nil keyEquivalent:@""];
                item.submenu = [[NSMenu alloc] initWithTitle:part[1]];
                [g_added addObject:item];
                [outer addObject:menu];
                menu = item.submenu;
            } else if ([kind isEqualToString:@"E"] && outer.count > 0) {
                menu = outer.lastObject;
                [outer removeLastObject];
            }
        }
        return g_pipe[0];
    }
}

void redcell_menu_marks(const uint8_t *marks, uint64_t len) {
    @autoreleasepool { g_marks = [NSData dataWithBytes:marks length:(NSUInteger)len]; }
}

int32_t redcell_is_dark(void) {
    @autoreleasepool {
        NSAppearanceName name = [NSApplication.sharedApplication.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
        return [name isEqualToString:NSAppearanceNameDarkAqua];
    }
}

uint32_t redcell_dates(void) {
    @autoreleasepool {
        NSDateFormatter *short_date = [NSDateFormatter new];
        short_date.dateStyle = NSDateFormatterShortStyle;
        short_date.timeStyle = NSDateFormatterNoStyle;
        uint32_t first = 0;
        NSString *format = short_date.dateFormat;
        for (NSUInteger i = 0; i < format.length; i++) {
            unichar c = [format characterAtIndex:i];
            if (c == 'M' || c == 'L') c = 'm';
            if (c == 'y' || c == 'm' || c == 'd') { if (!first) first = c; }
            else if (first) return first << 8 | (c == '-' || c == '.' ? c : '/');
        }
        return 0;
    }
}

int32_t redcell_menu_next(void) {
    int32_t number = -1;
    if (g_pipe[0] < 0 || read(g_pipe[0], &number, sizeof number) != (ssize_t)sizeof number) return -1;
    return number;
}
