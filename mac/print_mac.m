// Printing, through the same window every Mac app shows.
#include "mac.h"

#import <AppKit/AppKit.h>
#import <PDFKit/PDFKit.h>

uint32_t redcell_paper(void) {
    @autoreleasepool {
        // Asking can take a moment the first time, as the Mac looks for the printer.
        static uint32_t known = 0;
        if (known) return known;
        NSSize size = NSPrintInfo.sharedPrintInfo.paperSize;
        double w = MIN(size.width, size.height) * 10, h = MAX(size.width, size.height) * 10;
        if (w < 1000 || h > 65535) return 0;
        return known = (uint32_t)w << 16 | (uint32_t)h;
    }
}

int32_t redcell_print_pdf(const uint8_t *pdf, uint64_t len, const uint8_t *title, uint64_t title_len) {
    @autoreleasepool {
        if (!NSThread.isMainThread) return -1;
        PDFDocument *doc = [[PDFDocument alloc] initWithData:[NSData dataWithBytes:pdf length:(NSUInteger)len]];
        if (!doc || doc.pageCount == 0) return -1;
        NSPrintInfo *info = [NSPrintInfo.sharedPrintInfo copy];
        // The pages have margins of their own.
        info.topMargin = info.bottomMargin = info.leftMargin = info.rightMargin = 0;
        // The first page says which paper to use, and pages that lie the other way are turned.
        NSSize page = [[doc pageAtIndex:0] boundsForBox:kPDFDisplayBoxMediaBox].size;
        info.paperSize = NSMakeSize(MIN(page.width, page.height), MAX(page.width, page.height));
        info.orientation = page.width > page.height ? NSPaperOrientationLandscape : NSPaperOrientationPortrait;
        NSPrintOperation *run = [doc printOperationForPrintInfo:info scalingMode:kPDFPrintPageScaleNone autoRotate:YES];
        if (!run) return -1;
        run.jobTitle = [[NSString alloc] initWithBytes:title length:(NSUInteger)title_len encoding:NSUTF8StringEncoding] ?: @"Redcell";
        run.showsPrintPanel = YES;
        run.showsProgressPanel = YES;
        [run runOperation];
        return 0;
    }
}
