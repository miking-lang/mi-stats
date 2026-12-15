#ifndef MI_NORMAL_CPP
#define MI_NORMAL_CPP

#include "../../cpp/distributions/mi_normal.hpp"
#include "../utils/mi_error.cpp"
#include "./mi_rng.cpp"

extern "C" CAMLprim double mi_normal_lpdf_unwrapped(double y, double mu, double sigma) {
  return mi_catch([&] { return mi_normal_lpdf(y, mu, sigma); });
}

extern "C" CAMLprim value mi_normal_lpdf_wrapped(value y, value mu, value sigma) {
  CAMLparam3(y, mu, sigma);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_normal_lpdf(Double_val(y), Double_val(mu), Double_val(sigma));
  })));
}

extern "C" CAMLprim double mi_normal_rng_unwrapped(double mu, double sigma, value mt) {
  return mi_catch([&] { return mi_normal_rng(mu, sigma, Mi_rng_val(mt)); });
}

extern "C" CAMLprim value mi_normal_rng_wrapped(value mu, value sigma, value mt) {
  CAMLparam3(mu, sigma, mt);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_normal_rng(Double_val(mu), Double_val(sigma), Mi_rng_val(mt));
  })));
}

#endif
