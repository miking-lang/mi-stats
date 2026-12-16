#ifndef MI_LINALG_DENSE_CPP
#define MI_LINALG_DENSE_CPP

// OCaml stubs for `cpp/linalg/mi_linalg_dense.hpp`.
//
// The matrix arguments are values of the OCaml type `float mat` in
// `mi_linalg.ml`, i.e., records `{ rows : int; cols : int; data : float
// array }`. The OCaml side checks dimensions and allocates the outputs
// before calling, so no stub allocates on the OCaml heap: they are all
// `[@@noalloc]`.

#include "../../cpp/linalg/mi_linalg_dense.hpp"
#include "../utils/mi_error.cpp"
#include "../utils/mi_vector_conv.cpp"

#include <caml/mlvalues.h>
#include <caml/alloc.h>

inline intnat mi_mat_rows(value m) { return Long_val(Field(m, 0)); }
inline intnat mi_mat_cols(value m) { return Long_val(Field(m, 1)); }
inline intnat mi_mat_len(value m) { return mi_mat_rows(m) * mi_mat_cols(m); }
inline double *mi_mat_data(value m) { return arrayf_data(Field(m, 2)); }

extern "C" CAMLprim value mi_linalg_mul(value a, value b, value out) {
  mi_catch([&] {
    mi_linalg_mul(mi_mat_rows(a), mi_mat_cols(a), mi_mat_cols(b),
                  mi_mat_data(a), mi_mat_data(b), mi_mat_data(out));
  });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_pow(value a, value p, value out) {
  mi_catch([&] { mi_linalg_pow(mi_mat_rows(a), mi_mat_data(a), Long_val(p), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_transpose(value a, value out) {
  mi_catch([&] { mi_linalg_transpose(mi_mat_rows(a), mi_mat_cols(a), mi_mat_data(a), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_add(value a, value b, value out) {
  mi_catch([&] { mi_linalg_add(mi_mat_len(a), mi_mat_data(a), mi_mat_data(b), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_scale_unwrapped(double s, value a, value out) {
  mi_catch([&] { mi_linalg_scale(mi_mat_len(a), s, mi_mat_data(a), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_scale_wrapped(value s, value a, value out) {
  return mi_linalg_scale_unwrapped(Double_val(s), a, out);
}

extern "C" CAMLprim value mi_linalg_elem_mul(value a, value b, value out) {
  mi_catch([&] { mi_linalg_elem_mul(mi_mat_len(a), mi_mat_data(a), mi_mat_data(b), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_elem_pow_unwrapped(value a, double p, value out) {
  mi_catch([&] { mi_linalg_elem_pow(mi_mat_len(a), mi_mat_data(a), p, mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_elem_pow_wrapped(value a, value p, value out) {
  return mi_linalg_elem_pow_unwrapped(a, Double_val(p), out);
}

extern "C" CAMLprim double mi_linalg_sum_unwrapped(value a) {
  return mi_catch([&] { return mi_linalg_sum(mi_mat_len(a), mi_mat_data(a)); });
}

extern "C" CAMLprim value mi_linalg_sum_wrapped(value a) {
  return caml_copy_double(mi_linalg_sum_unwrapped(a));
}

extern "C" CAMLprim value mi_linalg_normalize(value a, value out) {
  mi_catch([&] { mi_linalg_normalize(mi_mat_len(a), mi_mat_data(a), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim value mi_linalg_row_sums(value a, value out) {
  mi_catch([&] { mi_linalg_row_sums(mi_mat_rows(a), mi_mat_cols(a), mi_mat_data(a), mi_mat_data(out)); });
  return Val_unit;
}

extern "C" CAMLprim double mi_linalg_normalize_rows_unwrapped(value a, value out) {
  return mi_catch([&] {
    return mi_linalg_normalize_rows(mi_mat_rows(a), mi_mat_cols(a), mi_mat_data(a), mi_mat_data(out));
  });
}

extern "C" CAMLprim value mi_linalg_normalize_rows_wrapped(value a, value out) {
  // `out` is not used after the allocation, so it needs no root.
  return caml_copy_double(mi_linalg_normalize_rows_unwrapped(a, out));
}

#endif
