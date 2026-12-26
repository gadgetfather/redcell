// Where there is no menu bar at the top of the screen.
#include "mac.h"

int32_t redcell_menu_install(const uint8_t *spec, uint64_t len) { (void)spec; (void)len; return -1; }
void redcell_menu_marks(const uint8_t *marks, uint64_t len) { (void)marks; (void)len; }
int32_t redcell_menu_next(void) { return -1; }
int32_t redcell_print_pdf(const uint8_t *pdf, uint64_t len, const uint8_t *title, uint64_t title_len) {
    (void)pdf; (void)len; (void)title; (void)title_len;
    return -1;
}
