// Where there is no menu bar at the top of the screen.
#include "mac.h"
#include <string.h>

int32_t redcell_menu_install(const uint8_t *spec, uint64_t len) { (void)spec; (void)len; return -1; }
void redcell_menu_marks(const uint8_t *marks, uint64_t len) { (void)marks; (void)len; }
int32_t redcell_menu_next(void) { return -1; }
int32_t redcell_print_pdf(const uint8_t *pdf, uint64_t len, const uint8_t *title, uint64_t title_len) {
    (void)pdf; (void)len; (void)title; (void)title_len;
    return -1;
}

// Only the app's own font, Inter, has faces here. Pictures for the docs need its slanted ones.
uint64_t redcell_face_name(const uint8_t *family, uint64_t len, uint32_t look, uint8_t *out, uint64_t room) {
    (void)family;
    const char *name = look & 1 ? "Inter-SemiBoldItalic" : "Inter-Italic";
    uint64_t n = strlen(name);
    if (len != 0 || !(look & 2) || n > room) return 0;
    memcpy(out, name, n);
    return n;
}
int32_t redcell_is_dark(void) { return 0; }
uint32_t redcell_paper(void) { return 0; }
uint32_t redcell_dates(void) { return 0; }
uint64_t redcell_face_load(const uint8_t *family, uint64_t len, uint32_t look) { (void)family; (void)len; (void)look; return 0; }
void redcell_face_take(uint8_t *out, uint64_t room) { (void)out; (void)room; }
void redcell_files_watch(void) {}
uint64_t redcell_file_next(uint8_t *out, uint64_t room) { (void)out; (void)room; return 0; }
