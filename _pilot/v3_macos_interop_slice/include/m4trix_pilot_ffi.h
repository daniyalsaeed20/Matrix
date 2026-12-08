#ifndef M4TRIX_PILOT_FFI_H
#define M4TRIX_PILOT_FFI_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Returns x + 1. */
int32_t m4trix_pilot_ping(int32_t x);

/* NUL-terminated static version string; caller must not free. */
const char *m4trix_pilot_version(void);

#ifdef __cplusplus
}
#endif

#endif /* M4TRIX_PILOT_FFI_H */
