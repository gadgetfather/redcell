// The functions mac.blood calls. All of them run on the main thread.
#pragma once
#include <stdint.h>

// Adds the menus that `spec` lists to the menu bar, once the window library has made it, in place of
// those of an earlier call. Answers a file descriptor that becomes readable when someone chooses a line, or -1.
//
// `spec` is UTF-8, one line for each step, with tabs between its parts:
//   M <title>                    starts a menu, or goes on with the one that has this title
//   I <number> <label> <keys>    a line; <keys> is such as "SC-s" for shift-command-S, or empty
//   S <label>                    starts a menu inside the menu
//   E                            ends it
//   -                            a divider
int32_t redcell_menu_install(const uint8_t *spec, uint64_t len);

// One byte for each number: 1 puts a tick beside the line, 2 makes it grey.
void redcell_menu_marks(const uint8_t *marks, uint64_t len);

// Writes the name of one face of a font family to `out`: `look` is 1 for bold, 2 for italic, 3 for both.
// An empty family means the app's own font, which has a name only when it slants. Answers the name's
// length, or 0 when the font isn't on this computer or `out` is too small.
uint64_t redcell_face_name(const uint8_t *family, uint64_t len, uint32_t look, uint8_t *out, uint64_t room);

// Makes a font file of one face, with the tables a PDF needs, and answers its length: 0 when the font
// isn't on this computer or has no TrueType shapes. `redcell_face_take` then copies it.
uint64_t redcell_face_load(const uint8_t *family, uint64_t len, uint32_t look);
void redcell_face_take(uint8_t *out, uint64_t room);

// Starts listening for files to open, from the Finder or the Dock. Call it before there is a window.
void redcell_files_watch(void);

// Writes the path of the next file to open, and answers its length, or 0 when there is none.
uint64_t redcell_file_next(uint8_t *out, uint64_t room);

// Takes the lock file at `path`, making it if need be, until the app ends. Answers 1, or 0 when another
// app has it or it can't be made.
int32_t redcell_claim(const uint8_t *path, uint64_t len);

// The number of a chosen line, or -1 when there are no more.
int32_t redcell_menu_next(void);

// Whether the Mac is dark. When that changes, the menu's file descriptor becomes readable too.
int32_t redcell_is_dark(void);

// The printer's paper in tenths of a point: the width in the upper 16 bits and the height in the lower, or 0.
uint32_t redcell_paper(void);

// How the person writes short dates: 'd', 'm' or 'y' for what comes first in the upper 8 of 16 bits,
// and what stands between the numbers in the lower 8. 0 when that isn't known.
uint32_t redcell_dates(void);

// Shows the print window for a PDF, and prints it if the person says so. Answers 0, or -1 if the PDF
// can't be read or there is nothing to print with.
int32_t redcell_print_pdf(const uint8_t *pdf, uint64_t len, const uint8_t *title, uint64_t title_len);
