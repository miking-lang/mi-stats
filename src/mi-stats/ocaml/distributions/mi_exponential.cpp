#ifndef MI_EXPONENTIAL_CPP
#define MI_EXPONENTIAL_CPP

#include "../../cpp/distributions/mi_exponential.hpp"
#include "../utils/mi_error.cpp"
#include "./mi_rng.cpp"

extern "C" CAMLprim double mi_exponential_lpdf_unwrapped(double y, double beta) {
  return mi_catch([&] { return mi_exponential_lpdf(y, beta); });
}

extern "C" CAMLprim value mi_exponential_lpdf_wrapped(value y, value beta) {
  CAMLparam2(y, beta);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_exponential_lpdf(Double_val(y), Double_val(beta));
  })));
}

extern "C" CAMLprim double mi_exponential_rng_unwrapped(double beta, value mt) {
  return mi_catch([&] { return mi_exponential_rng(beta, Mi_rng_val(mt)); });
}

extern "C" CAMLprim value mi_exponential_rng_wrapped(value beta, value mt) {
  CAMLparam2(beta, mt);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_exponential_rng(Double_val(beta), Mi_rng_val(mt));
  })));
}

#endif
