#ifndef MI_DIRICHLET_CPP
#define MI_DIRICHLET_CPP

#include "../../cpp/distributions/mi_dirichlet.hpp"
#include "../utils/mi_error.cpp"
#include "./mi_rng.cpp"
#include "../utils/mi_vector_conv.cpp"

extern "C" CAMLprim double mi_dirichlet_lpdf_unwrapped(value theta, value alpha) {
  return mi_catch([&] { return mi_dirichlet_lpdf(arrayf_view(theta), arrayf_view(alpha)); });
}

extern "C" CAMLprim value mi_dirichlet_lpdf_wrapped(value theta, value alpha) {
  CAMLparam2(theta, alpha);
  CAMLreturn(caml_copy_double(mi_catch([&] {
    return mi_dirichlet_lpdf(arrayf_view(theta), arrayf_view(alpha));
  })));
}

// Allocates the result only after the view of alpha is no longer used.
static value mi_dirichlet_rng_impl(value alpha, value mt) {
  Eigen::VectorXd tmp = mi_catch([&] { return mi_dirichlet_rng(arrayf_view(alpha), Mi_rng_val(mt)); });
  value res = caml_alloc_float_array(tmp.size());
  for (Eigen::Index i = 0; i < tmp.size(); i++) {
    Store_double_flat_field(res, i, tmp[i]);
  }
  return res;
}

extern "C" CAMLprim value mi_dirichlet_rng_unwrapped(value alpha, value mt) {
  return mi_dirichlet_rng_impl(alpha, mt);
}

extern "C" CAMLprim value mi_dirichlet_rng_wrapped(value alpha, value mt) {
  CAMLparam2(alpha, mt);
  CAMLreturn(mi_dirichlet_rng_impl(alpha, mt));
}

#endif
