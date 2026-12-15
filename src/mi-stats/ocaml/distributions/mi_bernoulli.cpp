#ifndef MI_BERNOULLI_CPP
#define MI_BERNOULLI_CPP

#include "../../cpp/distributions/mi_bernoulli.hpp"
#include "../utils/mi_error.cpp"
#include "./mi_rng.cpp"

extern "C" CAMLprim double mi_bernoulli_lpmf_unwrapped(value y, double theta) {
  return mi_catch([&] { return mi_bernoulli_lpmf(Bool_val(y), theta); });
}

extern "C" CAMLprim value mi_bernoulli_lpmf_wrapped(value y, value theta) {
  CAMLparam2(y, theta);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_bernoulli_lpmf(Bool_val(y), Double_val(theta));
  })));
}

extern "C" CAMLprim value mi_bernoulli_rng_unwrapped(double theta, value mt) {
  return Val_bool(mi_catch([&] { return mi_bernoulli_rng(theta, Mi_rng_val(mt)); }));
}

extern "C" CAMLprim value mi_bernoulli_rng_wrapped(value theta, value mt) {
  CAMLparam2(theta, mt);
  CAMLreturn(Val_bool(mi_catch([&] {
    return mi_bernoulli_rng(Double_val(theta), Mi_rng_val(mt));
  })));
}

#endif
