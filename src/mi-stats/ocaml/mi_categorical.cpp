#ifndef MI_CATEGORICAL_CPP
#define MI_CATEGORICAL_CPP

#include "../cpp/mi_categorical.hpp"
#include "./mi_error.cpp"
#include "./mi_rng.cpp"
#include "./mi_vector_conv.cpp"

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
