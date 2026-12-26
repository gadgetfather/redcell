// The names of font faces, which the window library needs to draw bold and italic.
#include "mac.h"

#import <AppKit/AppKit.h>

uint64_t redcell_face_name(const uint8_t *family, uint64_t len, uint32_t look, uint8_t *out, uint64_t room) {
    @autoreleasepool {
        BOOL bold = look & 1, italic = (look & 2) != 0;
        NSString *asked = [[NSString alloc] initWithBytes:family length:(NSUInteger)len encoding:NSUTF8StringEncoding];
        if (!asked) return 0;
        if (asked.length == 0) {
            // The system font slants only when asked by file, so its closest relative stands in for it.
            if (!italic) return 0;
            asked = @"Helvetica Neue";
        }
        NSFontManager *fonts = NSFontManager.sharedFontManager;
        NSFontTraitMask traits = italic ? NSItalicFontMask : 0;
        NSFont *face = [fonts fontWithFamily:asked traits:traits weight:bold ? 9 : 5 size:13];
        if (!face) {
            // Some files name one face, such as Georgia-Bold, and not every family slants.
            NSString *name = [NSFont fontWithName:asked size:13].familyName ?: asked;
            face = [fonts fontWithFamily:name traits:traits weight:bold ? 9 : 5 size:13] ?: [fonts fontWithFamily:name traits:0 weight:bold ? 9 : 5 size:13];
        }
        NSData *name = [face.fontName dataUsingEncoding:NSUTF8StringEncoding];
        // A name with a dot in front belongs to the system and can't be looked up.
        if (!name || name.length == 0 || name.length > room || [face.fontName hasPrefix:@"."]) return 0;
        memcpy(out, name.bytes, name.length);
        return name.length;
    }
}
