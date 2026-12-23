/* getentropy() for glibc older than 2.25, which the Blood runtime calls. */
#include <errno.h>
#include <fcntl.h>
#include <stddef.h>
#include <unistd.h>

int getentropy(void *buffer, size_t length) {
    int fd = open("/dev/urandom", O_RDONLY | O_CLOEXEC);
    if (fd < 0)
        return -1;
    unsigned char *out = buffer;
    while (length > 0) {
        ssize_t n = read(fd, out, length);
        if (n < 0 && errno == EINTR)
            continue;
        if (n <= 0) {
            close(fd);
            errno = EIO;
            return -1;
        }
        out += n;
        length -= (size_t)n;
    }
    close(fd);
    return 0;
}
