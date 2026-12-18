#ifndef MI_CATEGORICAL_HPP
#define MI_CATEGORICAL_HPP

#include <stan/math/prim/prob/categorical_lpmf.hpp>
#include <stan/math/prim/prob/categorical_rng.hpp>

#include "./mi_rng.hpp"

// 1-based, as in Stan.
inline double mi_categorical_lpmf(intnat n, const Eigen::Ref<const Eigen::ArrayXd> &theta) {
  // Outcomes outside 1..K have probability 0, but theta must still be valid.
  // Checking the range here also keeps n within int before Stan sees it.
  if (n < 1 || n > theta.size()) {
    stan::math::categorical_lpmf(1, theta.matrix());
    return -static_cast<double>(INFINITY);
  }
  return stan::math::categorical_lpmf(static_cast<int>(n), theta.matrix());
}

inline int mi_categorical_rng(const Eigen::Ref<const Eigen::ArrayXd> &theta, mi_rng &rng) {
  // Stan takes a concrete VectorXd, so this copies.
  return stan::math::categorical_rng(theta.matrix(), rng);
}

#endif
