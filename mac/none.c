// Where there is no menu bar at the top of the screen.
#include "menu.h"

int32_t redcell_menu_install(const uint8_t *spec, uint64_t len) { (void)spec; (void)len; return -1; }
void redcell_menu_marks(const uint8_t *marks, uint64_t len) { (void)marks; (void)len; }
int32_t redcell_menu_next(void) { return -1; }
