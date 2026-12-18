#ifndef MI_LINALG_RATE_CPP
#define MI_LINALG_RATE_CPP

// OCaml stubs for `cpp/linalg/mi_linalg_rate.hpp`; see
// `mi_linalg_dense.cpp` for the conventions. A decomposition is a
// plain float array of length `mi_linalg_rate_decomposition_size n`.

#include "../../cpp/linalg/mi_linalg_rate.hpp"
#include "./mi_linalg_dense.cpp"

// q : float mat (n x n), pi : float array (n), dec : float array.
// Returns false if the eigendecomposition did not converge.
extern "C" CAMLprim value mi_linalg_rate_decompose(value q, value pi, value dec) {
  bool ok = mi_catch([&] {
    return mi_linalg_rate_decompose(mi_mat_rows(q), mi_mat_data(q), arrayf_data(pi), arrayf_data(dec));
  });
  return Val_bool(ok);
}

// n : int, dec : float array, out : float mat (n x n).
extern "C" CAMLprim value mi_linalg_rate_transition_unwrapped(value n, double t, value dec, value out) {
  mi_catch([&] { mi_linalg_rate_transition(Long_val(n), t, arrayf_data(dec), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_rate_transition_wrapped(value n, value t, value dec, value out) {
  return mi_linalg_rate_transition_unwrapped(n, Double_val(t), dec, out);
}

#endif
