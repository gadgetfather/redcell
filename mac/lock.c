// Lock files that the system lets go of whatever way the app ends.
#include "mac.h"
#include <fcntl.h>
#include <string.h>
#include <sys/file.h>
#include <unistd.h>

int32_t redcell_claim(const uint8_t *path, uint64_t len) {
    char name[1024];
    if (len >= sizeof name) return 0;
    memcpy(name, path, len);
    name[len] = 0;
    int fd = open(name, O_RDWR | O_CREAT | O_CLOEXEC, 0600);
    if (fd < 0) return 0;
    if (flock(fd, LOCK_EX | LOCK_NB) == 0) return 1;  // Stays open on purpose.
    close(fd);
    return 0;
}
