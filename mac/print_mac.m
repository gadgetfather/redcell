// Printing, through the same window every Mac app shows.
#include "mac.h"

#import <AppKit/AppKit.h>
#import <PDFKit/PDFKit.h>

int32_t redcell_print_pdf(const uint8_t *pdf, uint64_t len, const uint8_t *title, uint64_t title_len) {
    @autoreleasepool {
        if (!NSThread.isMainThread) return -1;
        PDFDocument *doc = [[PDFDocument alloc] initWithData:[NSData dataWithBytes:pdf length:(NSUInteger)len]];
        if (!doc || doc.pageCount == 0) return -1;
        NSPrintInfo *info = [NSPrintInfo.sharedPrintInfo copy];
        // The pages have margins of their own.
        info.topMargin = info.bottomMargin = info.leftMargin = info.rightMargin = 0;
        // Fitting would shrink every page into the printer's own margins, so only a page that is too big for the paper is fitted.
        NSSize page = [[doc pageAtIndex:0] boundsForBox:kPDFDisplayBoxMediaBox].size, paper = info.paperSize;
        BOOL fits = MIN(page.width, page.height) <= MIN(paper.width, paper.height) + 1 && MAX(page.width, page.height) <= MAX(paper.width, paper.height) + 1;
        NSPrintOperation *run = [doc printOperationForPrintInfo:info scalingMode:fits ? kPDFPrintPageScaleNone : kPDFPrintPageScaleDownToFit autoRotate:YES];
        if (!run) return -1;
        run.jobTitle = [[NSString alloc] initWithBytes:title length:(NSUInteger)title_len encoding:NSUTF8StringEncoding] ?: @"Redcell";
        run.showsPrintPanel = YES;
        run.showsProgressPanel = YES;
        [run runOperation];
        return 0;
    }
}
