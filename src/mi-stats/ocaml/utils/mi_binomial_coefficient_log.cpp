#ifndef MI_BINOMIAL_COEFFICIENT_LOG_CPP
#define MI_BINOMIAL_COEFFICIENT_LOG_CPP

#include "../../cpp/utils/mi_binomial_coefficient_log.hpp"
#include "./mi_error.cpp"

#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>

extern "C" CAMLprim double mi_binomial_coefficient_log_unwrapped(intnat n, intnat k) {
  return mi_catch([&] { return mi_binomial_coefficient_log(n, k); });
}

extern "C" CAMLprim value mi_binomial_coefficient_log_wrapped(value n, value k) {
  CAMLparam2(n, k);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_binomial_coefficient_log(Long_val(n), Long_val(k));
  })));
}

#endif
