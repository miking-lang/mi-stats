#ifndef MI_LINALG_DENSE_HPP
#define MI_LINALG_DENSE_HPP

// Dense real matrices.
//
// A matrix is a contiguous row-major buffer of doubles; its dimensions
// are passed separately. Every function reads its inputs through
// `Eigen::Map`s and writes into a caller-provided output buffer, which
// must not overlap the inputs. The only heap allocations are the
// temporaries of `mi_linalg_pow` and of products larger than 4x4.

#include <cmath>

// Stan's Eigen header must come first, so that Eigen uses Stan's
// (throwing) `eigen_assert`.
#include <stan/math/prim/fun/Eigen.hpp>

using mi_rmat = Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::RowMajor>;
using mi_rmat_map = Eigen::Map<mi_rmat>;
using mi_rmat_cmap = Eigen::Map<const mi_rmat>;
using mi_arr_map = Eigen::Map<Eigen::ArrayXd>;
using mi_arr_cmap = Eigen::Map<const Eigen::ArrayXd>;

template <int N>
using mi_rmat_fixed = Eigen::Matrix<double, N, N, Eigen::RowMajor>;
template <int N>
using mi_rvec_fixed = Eigen::Matrix<double, 1, N, Eigen::RowMajor>;

// Fixed-size kernels for the small sizes used in phylogenetic models,
// where Eigen's dynamic-size product overhead dominates.
template <int N>
inline void mi_linalg_mul_square_fixed(const double *a, const double *b, double *out) {
  Eigen::Map<mi_rmat_fixed<N>>(out).noalias() =
    Eigen::Map<const mi_rmat_fixed<N>>(a) * Eigen::Map<const mi_rmat_fixed<N>>(b);
}

template <int N>
inline void mi_linalg_mul_rvec_fixed(const double *a, const double *b, double *out) {
  Eigen::Map<mi_rvec_fixed<N>>(out).noalias() =
    Eigen::Map<const mi_rvec_fixed<N>>(a) * Eigen::Map<const mi_rmat_fixed<N>>(b);
}

// out (m x n) = a (m x k) * b (k x n)
inline void mi_linalg_mul(Eigen::Index m, Eigen::Index k, Eigen::Index n,
                          const double *a, const double *b, double *out) {
  if (k == n && (m == k || m == 1)) {
    bool square = m == k;
    switch (k) {
    case 2: square ? mi_linalg_mul_square_fixed<2>(a, b, out) : mi_linalg_mul_rvec_fixed<2>(a, b, out); return;
    case 3: square ? mi_linalg_mul_square_fixed<3>(a, b, out) : mi_linalg_mul_rvec_fixed<3>(a, b, out); return;
    case 4: square ? mi_linalg_mul_square_fixed<4>(a, b, out) : mi_linalg_mul_rvec_fixed<4>(a, b, out); return;
    default: break;
    }
  }
  mi_rmat_map(out, m, n).noalias() = mi_rmat_cmap(a, m, k) * mi_rmat_cmap(b, k, n);
}

// out (n x n) = a^p, for a square a and p >= 0, by repeated squaring.
inline void mi_linalg_pow(Eigen::Index n, const double *a, long p, double *out) {
  mi_rmat_map res(out, n, n);
  if (p == 0) {
    res.setIdentity();
    return;
  }
  mi_rmat base = mi_rmat_cmap(a, n, n);
  mi_rmat tmp(n, n);
  // Square up to the lowest set bit of p, whose power starts the
  // result, so we never multiply by the identity.
  while (!(p & 1)) {
    tmp.noalias() = base * base;
    base.swap(tmp);
    p >>= 1;
  }
  res = base;
  for (p >>= 1; p != 0; p >>= 1) {
    tmp.noalias() = base * base;
    base.swap(tmp);
    if (p & 1) {
      tmp.noalias() = res * base;
      res = tmp;
    }
  }
}

// out (n x m) = a^T, a (m x n)
inline void mi_linalg_transpose(Eigen::Index m, Eigen::Index n, const double *a, double *out) {
  mi_rmat_map(out, n, m) = mi_rmat_cmap(a, m, n).transpose();
}

inline void mi_linalg_add(Eigen::Index len, const double *a, const double *b, double *out) {
  mi_arr_map(out, len) = mi_arr_cmap(a, len) + mi_arr_cmap(b, len);
}

inline void mi_linalg_scale(Eigen::Index len, double s, const double *a, double *out) {
  mi_arr_map(out, len) = s * mi_arr_cmap(a, len);
}

inline void mi_linalg_elem_mul(Eigen::Index len, const double *a, const double *b, double *out) {
  mi_arr_map(out, len) = mi_arr_cmap(a, len) * mi_arr_cmap(b, len);
}

inline void mi_linalg_elem_pow(Eigen::Index len, const double *a, double p, double *out) {
  mi_arr_map(out, len) = mi_arr_cmap(a, len).pow(p);
}

inline double mi_linalg_sum(Eigen::Index len, const double *a) {
  return mi_arr_cmap(a, len).sum();
}

// out = a / (sum of all elements of a)
inline void mi_linalg_normalize(Eigen::Index len, const double *a, double *out) {
  mi_arr_map(out, len) = mi_arr_cmap(a, len) / mi_arr_cmap(a, len).sum();
}

// out (rows x 1) = the sum of each row of a (rows x cols)
inline void mi_linalg_row_sums(Eigen::Index rows, Eigen::Index cols, const double *a, double *out) {
  Eigen::Map<Eigen::VectorXd>(out, rows) = mi_rmat_cmap(a, rows, cols).rowwise().sum();
}

// out = a with each row divided by its sum. Returns the sum of the
// logarithms of the row sums, i.e., the log of the factor that was
// divided out of the whole matrix.
inline double mi_linalg_normalize_rows(Eigen::Index rows, Eigen::Index cols, const double *a, double *out) {
  mi_rmat_map o(out, rows, cols);
  o = mi_rmat_cmap(a, rows, cols);
  double log_factor = 0.0;
  for (Eigen::Index r = 0; r < rows; ++r) {
    double s = o.row(r).sum();
    o.row(r) /= s;
    log_factor += std::log(s);
  }
  return log_factor;
}

#endif
