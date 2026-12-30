#import "StdPatch/StdPatch.h"
#import "RadianTweaks-Swift.h"
#import <objc/runtime.h>

static void Watch(RTPatch *patch, const char *name, SEL selector, BOOL list) {
    __block void (*original)(id, SEL);
    original = (void *)RTHook(name, selector, imp_implementationWithBlock(^(NSView *view) {
        original(view, selector);
        if (!patch->on) return;
        if (list) [RTClosedDim updateList:view];
        else [RTClosedDim update:view];
    }));
}

static void Install(RTPatch *patch) {
    Watch(patch, RTRadianTabRow, @selector(layout), NO);
    Watch(patch, RTRadianTabRow, @selector(viewDidMoveToWindow), NO);
    Watch(patch, RTRadianTabList, @selector(layout), YES);
}

static void Apply(RTPatch *patch) {
    [RTClosedDim setOn:patch->on];
    for (NSView *row in RTViews(RTRadianTabRow)) [RTClosedDim update:row];
    // Folders, and what changes later, are found through the lists. Open ones may not be laid out again for a while.
    if (patch->on) for (NSView *list in RTViews(RTRadianTabList)) [RTClosedDim updateList:list];
}

static NSString *Verify(RTPatch *patch) { return [RTClosedDim problem:patch->on]; }

static BOOL Available(void) {
    Class row = RTClass(RTRadianTabRow);
    return class_getInstanceVariable(RTClass(RTRadianTabList), "tiles") && class_getInstanceVariable(row, "tab") && class_getInstanceVariable(row, "saved") && class_getInstanceVariable(row, "content");
}

RT_PATCH(DimClosedTabs) {
    .key = @"dimClosedTabs",
    .order = 67,
    .title = @"Dim Closed Tabs",
    .detail = @"Pinned and saved tabs fade while they’re closed, and so do folders with every tab in them closed.",
    .section = @"Tabs & Gestures",
    .color = RTColorIndigo,
    .glyph = @"<rect x='8' y='8' width='28' height='28' rx='8' opacity='0.55'/><path d='M26.5 15A7.5 7.5 0 1 0 29 25.5 6 6 0 0 1 26.5 15Z'/>",
    .classes = RTClasses(RTRadianTabList, RTRadianTabRow),
    .available = Available,
    .install = Install,
    .apply = Apply,
    .verify = Verify,
};