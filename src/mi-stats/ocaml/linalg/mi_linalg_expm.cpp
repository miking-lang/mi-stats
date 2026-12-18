#ifndef MI_LINALG_EXPM_CPP
#define MI_LINALG_EXPM_CPP

// OCaml stubs for `cpp/linalg/mi_linalg_expm.hpp`; see
// `mi_linalg_dense.cpp` for the conventions.

#include "../../cpp/linalg/mi_linalg_expm.hpp"
#include "./mi_linalg_dense.cpp"

extern "C" CAMLprim value mi_linalg_expm(value a, value out) {
  mi_catch([&] { mi_linalg_expm(mi_mat_rows(a), mi_mat_data(a), mi_mat_data(out)); });
  return Val_unit;
}

#endif
