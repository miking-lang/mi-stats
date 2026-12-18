#ifndef MI_LGAMMA_CPP
#define MI_LGAMMA_CPP

#include "../../cpp/utils/mi_lgamma.hpp"
#include "./mi_error.cpp"

#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>

extern "C" CAMLprim double mi_lgamma_unwrapped(double x) {
  return mi_catch([&] { return mi_lgamma(x); });
}

extern "C" CAMLprim value mi_lgamma_wrapped(value x) {
  CAMLparam1(x);
  CAMLreturn(caml_copy_double(mi_catch([&] { return mi_lgamma(Double_val(x)); })));
}

#endif
