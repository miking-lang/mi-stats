#ifndef MI_DIRICHLET_HPP
#define MI_DIRICHLET_HPP

#include <cmath>
#include <stdexcept>

#include <stan/math/prim/err/check_positive_finite.hpp>
#include <stan/math/prim/fun/lgamma.hpp>
#include <stan/math/prim/fun/lmultiply.hpp>
#include <stan/math/prim/prob/dirichlet_lpdf.hpp>
#include <stan/math/prim/prob/dirichlet_rng.hpp>

#include "./mi_rng.hpp"

// Called when Stan rejects the arguments to `dirichlet_lpdf`. Stan
// uses the same exceptions for bad parameters and for outcomes outside
// the support (not a simplex, or a different length than alpha), so we
// re-check alpha with an outcome that is certainly valid: bad
// parameters still throw, otherwise theta was outside the support.
inline double mi_dirichlet_lpdf_outside_support(const Eigen::Ref<const Eigen::ArrayXd> &alpha) {
  Eigen::VectorXd tmp = Eigen::VectorXd::Constant(alpha.size(), 1.0 / alpha.size());
  stan::math::dirichlet_lpdf(tmp, alpha.matrix());
  return -static_cast<double>(INFINITY);
}

inline double mi_dirichlet_lpdf(const Eigen::Ref<const Eigen::ArrayXd> &theta, const Eigen::Ref<const Eigen::ArrayXd> &alpha) {
  double lp;
  try {
    lp = stan::math::dirichlet_lpdf(theta.matrix(), alpha.matrix());
  }
  catch (std::domain_error &e) {
    return mi_dirichlet_lpdf_outside_support(alpha);
  }
  catch (std::invalid_argument &e) {
    return mi_dirichlet_lpdf_outside_support(alpha);
  }
  if (!std::isnan(lp)) return lp;
  // Stan computes (alpha_i - 1) * log(theta_i), which is NaN (-inf * 0)
  // when theta_i = 0 and alpha_i = 1; lmultiply takes that term as 0,
  // the density's continuous extension to the boundary.
  lp = stan::math::lgamma(alpha.sum());
  for (Eigen::Index i = 0; i < alpha.size(); ++i)
    lp += stan::math::lmultiply(alpha[i] - 1.0, theta[i]) - stan::math::lgamma(alpha[i]);
  return lp;
}

inline Eigen::VectorXd mi_dirichlet_rng(const Eigen::Ref<const Eigen::ArrayXd> &alpha, mi_rng &rng) {
  // Stan's rng does not check alpha itself.
  stan::math::check_positive_finite("dirichlet_rng", "prior sample sizes", alpha);
  // Stan takes a concrete VectorXd, so this copies.
  return stan::math::dirichlet_rng(alpha.matrix(), rng);
}

#endif
