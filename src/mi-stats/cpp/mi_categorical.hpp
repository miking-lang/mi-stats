#ifndef MI_CATEGORICAL_HPP
#define MI_CATEGORICAL_HPP

#include <stan/math/prim/prob/categorical_rng.hpp>

#include "./mi_rng.hpp"

// 1-based, as in Stan. The pmf is implemented in MCore (see stats.mc).
inline int mi_categorical_rng(const Eigen::Ref<const Eigen::ArrayXd> &theta, mi_rng &rng) {
  // Stan takes a concrete VectorXd, so this copies.
  return stan::math::categorical_rng(theta.matrix(), rng);
}

#endif
