#ifndef MI_LINALG_RATE_HPP
#define MI_LINALG_RATE_HPP

// Transition matrices exp(tQ) of a reversible rate matrix Q.
//
// With pi the stationary distribution of Q and D = diag(pi),
// reversibility (pi_i q_ij = pi_j q_ji) makes S = D^1/2 Q D^-1/2
// symmetric, so S = U L U^T with real eigenvalues L and orthogonal U,
// and
//
//   exp(tQ) = V exp(tL) V^-1,  V = D^-1/2 U,  V^-1 = U^T D^1/2.
//
// The decomposition is computed once per Q and stored in a buffer of
// length n + 2 n^2:
//
//   [ lambda (n) | V (n x n, row-major) | V^-1 (n x n, row-major) ]
//
// after which each transition matrix costs one scaled product.
//
// Checking that Q actually is reversible with respect to pi is left to
// the caller (see `mi_linalg.ml`). S is symmetrized before the
// eigendecomposition, so a tiny remaining asymmetry is harmless.

#include <cmath>

#include <stan/math/prim/fun/Eigen.hpp>
#include <Eigen/Eigenvalues>

#include "./mi_linalg_dense.hpp"

inline Eigen::Index mi_linalg_rate_decomposition_size(Eigen::Index n) {
  return n + 2 * n * n;
}

// Shared by the fixed and dynamic sizes: `Mat` and `Vec` are
// column-major Eigen types of the appropriate size.
template <typename Mat, typename Vec, typename RMap>
inline bool mi_linalg_rate_decompose_impl(Eigen::Index n, const double *q, const double *pi, double *dec) {
  Eigen::Map<const Vec> p(pi, n);
  Vec sq = p.array().sqrt();
  Vec isq = sq.cwiseInverse();
  Mat s = sq.asDiagonal() * RMap(q, n, n) * isq.asDiagonal();
  s = (0.5 * (s + s.transpose())).eval();
  Eigen::SelfAdjointEigenSolver<Mat> es(s);
  if (es.info() != Eigen::Success) return false;
  Eigen::Map<Vec>(dec, n) = es.eigenvalues();
  mi_rmat_map(dec + n, n, n) = isq.asDiagonal() * es.eigenvectors();
  mi_rmat_map(dec + n + n * n, n, n) = es.eigenvectors().transpose() * sq.asDiagonal();
  return true;
}

// Returns false if the eigendecomposition fails to converge.
inline bool mi_linalg_rate_decompose(Eigen::Index n, const double *q, const double *pi, double *dec) {
  switch (n) {
  case 2: return mi_linalg_rate_decompose_impl<Eigen::Matrix2d, Eigen::Vector2d, Eigen::Map<const mi_rmat_fixed<2>>>(n, q, pi, dec);
  case 3: return mi_linalg_rate_decompose_impl<Eigen::Matrix3d, Eigen::Vector3d, Eigen::Map<const mi_rmat_fixed<3>>>(n, q, pi, dec);
  case 4: return mi_linalg_rate_decompose_impl<Eigen::Matrix4d, Eigen::Vector4d, Eigen::Map<const mi_rmat_fixed<4>>>(n, q, pi, dec);
  default: return mi_linalg_rate_decompose_impl<Eigen::MatrixXd, Eigen::VectorXd, mi_rmat_cmap>(n, q, pi, dec);
  }
}

template <int N>
inline void mi_linalg_rate_transition_fixed(double t, const double *dec, double *out) {
  using Vec = Eigen::Matrix<double, N, 1>;
  Eigen::Map<const Vec> lambda(dec);
  Eigen::Map<const mi_rmat_fixed<N>> v(dec + N), vinv(dec + N + N * N);
  Eigen::Map<mi_rmat_fixed<N>>(out).noalias() =
    v * (t * lambda.array()).exp().matrix().asDiagonal() * vinv;
}

// out (n x n) = exp(tQ), from the decomposition of Q.
inline void mi_linalg_rate_transition(Eigen::Index n, double t, const double *dec, double *out) {
  switch (n) {
  case 2: mi_linalg_rate_transition_fixed<2>(t, dec, out); return;
  case 3: mi_linalg_rate_transition_fixed<3>(t, dec, out); return;
  case 4: mi_linalg_rate_transition_fixed<4>(t, dec, out); return;
  default: break;
  }
  Eigen::Map<const Eigen::VectorXd> lambda(dec, n);
  mi_rmat_cmap v(dec + n, n, n), vinv(dec + n + n * n, n, n);
  mi_rmat_map(out, n, n).noalias() =
    v * (t * lambda.array()).exp().matrix().asDiagonal() * vinv;
}

#endif
