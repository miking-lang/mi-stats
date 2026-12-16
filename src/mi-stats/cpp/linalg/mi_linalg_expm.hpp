#ifndef MI_LINALG_EXPM_HPP
#define MI_LINALG_EXPM_HPP

// The matrix exponential of a general square matrix, via Stan (Pade
// approximation with scaling and squaring). For reversible rate
// matrices, `mi_linalg_rate.hpp` is both faster and more accurate.

#include <stan/math/prim/fun/Eigen.hpp>
#include <stan/math/prim/fun/matrix_exp.hpp>

#include "./mi_linalg_dense.hpp"

// out (n x n) = exp(a), a (n x n). Allocates temporaries.
inline void mi_linalg_expm(Eigen::Index n, const double *a, double *out) {
  if (n == 0) return;
  mi_rmat_map(out, n, n) = stan::math::matrix_exp(mi_rmat_cmap(a, n, n));
}

#endif
