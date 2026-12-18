#ifndef MI_CATEGORICAL_CPP
#define MI_CATEGORICAL_CPP

#include "../../cpp/distributions/mi_categorical.hpp"
#include "../utils/mi_error.cpp"
#include "./mi_rng.cpp"
#include "../utils/mi_vector_conv.cpp"

extern "C" CAMLprim double mi_categorical_lpmf_unwrapped(intnat n, value theta) {
  return mi_catch([&] { return mi_categorical_lpmf(n, arrayf_view(theta)); });
}

extern "C" CAMLprim value mi_categorical_lpmf_wrapped(value n, value theta) {
  CAMLparam2(n, theta);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_categorical_lpmf(Long_val(n), arrayf_view(theta));
  })));
}

extern "C" CAMLprim value mi_categorical_rng_unwrapped(value theta, value mt) {
  return Val_long(mi_catch([&] { return mi_categorical_rng(arrayf_view(theta), Mi_rng_val(mt)); }));
}

extern "C" CAMLprim value mi_categorical_rng_wrapped(value theta, value mt) {
  CAMLparam2(theta, mt);
  CAMLreturn(Val_long(mi_catch([&] {
    return mi_categorical_rng(arrayf_view(theta), Mi_rng_val(mt));
  })));
}

#endif
