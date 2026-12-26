// The functions mac.blood calls. All of them run on the main thread.
#pragma once
#include <stdint.h>

// Adds the menus that `spec` lists to the menu bar, once the window library has made it. Answers a
// file descriptor that becomes readable when someone chooses a line, or -1.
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

// The number of a chosen line, or -1 when there are no more.
int32_t redcell_menu_next(void);

// Shows the print window for a PDF, and prints it if the person says so. Answers 0, or -1 if the PDF
// can't be read or there is nothing to print with.
int32_t redcell_print_pdf(const uint8_t *pdf, uint64_t len, const uint8_t *title, uint64_t title_len);
