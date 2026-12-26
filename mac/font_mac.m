// The names of font faces, which the window library needs to draw bold and italic, and their files for PDFs.
#include "mac.h"

#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>

static NSFont *face_for(const uint8_t *family, uint64_t len, uint32_t look) {
    BOOL bold = look & 1, italic = (look & 2) != 0;
    NSString *asked = [[NSString alloc] initWithBytes:family length:(NSUInteger)len encoding:NSUTF8StringEncoding];
    if (!asked) return nil;
    if (asked.length == 0) {
        // The system font slants only when asked by file, so its closest relative stands in for it.
        if (!italic) return nil;
        asked = @"Helvetica Neue";
    }
    NSFontManager *fonts = NSFontManager.sharedFontManager;
    NSFontTraitMask traits = italic ? NSItalicFontMask : 0;
    NSFont *face = [fonts fontWithFamily:asked traits:traits weight:bold ? 9 : 5 size:13];
    if (face) return face;
    // Some files name one face, such as Georgia-Bold, and not every family slants.
    NSString *name = [NSFont fontWithName:asked size:13].familyName ?: asked;
    return [fonts fontWithFamily:name traits:traits weight:bold ? 9 : 5 size:13] ?: [fonts fontWithFamily:name traits:0 weight:bold ? 9 : 5 size:13];
}

uint64_t redcell_face_name(const uint8_t *family, uint64_t len, uint32_t look, uint8_t *out, uint64_t room) {
    @autoreleasepool {
        NSFont *face = face_for(family, len, look);
        NSData *name = [face.fontName dataUsingEncoding:NSUTF8StringEncoding];
        // A name with a dot in front belongs to the system and can't be looked up.
        if (!name || name.length == 0 || name.length > room || [face.fontName hasPrefix:@"."]) return 0;
        memcpy(out, name.bytes, name.length);
        return name.length;
    }
}

static NSData *g_face = nil;

static void add_u16(NSMutableData *d, uint32_t x) { uint8_t b[2] = {(uint8_t)(x >> 8), (uint8_t)x}; [d appendBytes:b length:2]; }
static void add_u32(NSMutableData *d, uint32_t x) { add_u16(d, x >> 16); add_u16(d, x & 0xFFFF); }

uint64_t redcell_face_load(const uint8_t *family, uint64_t len, uint32_t look) {
    @autoreleasepool {
        g_face = nil;
        NSFont *face = face_for(family, len, look);
        if (!face) return 0;
        // Many families share one file, so the face's own tables go into a new one. They are in order of name.
        static const char *const NAMES[] = {"cmap", "cvt ", "fpgm", "glyf", "head", "hhea", "hmtx", "loca", "maxp", "prep"};
        NSMutableData *index = [NSMutableData data], *body = [NSMutableData data];
        uint32_t count = 0, tags[10];
        NSData *found[10];
        for (int i = 0; i < 10; i++) {
            uint32_t tag = (uint32_t)(uint8_t)NAMES[i][0] << 24 | (uint32_t)(uint8_t)NAMES[i][1] << 16 | (uint32_t)(uint8_t)NAMES[i][2] << 8 | (uint8_t)NAMES[i][3];
            NSData *table = CFBridgingRelease(CTFontCopyTable((__bridge CTFontRef)face, tag, kCTFontTableOptionNoOptions));
            if (table.length == 0) {
                if (i == 1 || i == 2 || i == 9) continue;
                return 0;
            }
            tags[count] = tag;
            found[count++] = table;
        }
        uint32_t at = 12 + count * 16;
        add_u32(index, 0x00010000);
        add_u16(index, count);
        // Three numbers that help a binary search, which no reader here makes.
        for (int i = 0; i < 3; i++) add_u16(index, 0);
        for (uint32_t i = 0; i < count; i++) {
            uint32_t size = (uint32_t)found[i].length;
            add_u32(index, tags[i]);
            add_u32(index, 0);
            add_u32(index, at + (uint32_t)body.length);
            add_u32(index, size);
            [body appendData:found[i]];
            [body increaseLengthBy:(4 - size % 4) % 4];
        }
        [index appendData:body];
        g_face = index;
        return index.length;
    }
}

void redcell_face_take(uint8_t *out, uint64_t room) {
    if (g_face.length > 0 && g_face.length <= room) memcpy(out, g_face.bytes, g_face.length);
    g_face = nil;
}
