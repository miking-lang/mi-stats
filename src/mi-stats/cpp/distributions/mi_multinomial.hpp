#ifndef MI_MULTINOMIAL_HPP
#define MI_MULTINOMIAL_HPP

#include <stdexcept>

#include <stan/math/prim/prob/multinomial_lpmf.hpp>
#include <stan/math/prim/prob/multinomial_rng.hpp>

#include "./mi_rng.hpp"

// Called when Stan rejects the arguments to `multinomial_lpmf`. Stan
// uses the same exceptions for bad parameters and for outcomes outside
// the support (negative counts, or a different number of categories
// than in theta), so we re-check theta with an outcome that is
// certainly valid: bad parameters still throw, otherwise the outcome
// was outside the support.
inline double mi_multinomial_lpmf_outside_support(const Eigen::Ref<const Eigen::ArrayXd> &theta) {
  std::vector<int> tmp(theta.size(), 1);
  stan::math::multinomial_lpmf(tmp, theta);
  return -static_cast<double>(INFINITY);
}

inline double mi_multinomial_lpmf(std::vector<int> y, const Eigen::Ref<const Eigen::ArrayXd> &theta) {
  try {
    return stan::math::multinomial_lpmf(y, theta);
  }
  catch (std::domain_error &e) {
    return mi_multinomial_lpmf_outside_support(theta);
  }
  catch (std::invalid_argument &e) {
    return mi_multinomial_lpmf_outside_support(theta);
  }
}

inline std::vector<int> mi_multinomial_rng(const Eigen::Ref<const Eigen::ArrayXd> &theta, int N, mi_rng &rng) {
  return stan::math::multinomial_rng(theta, N, rng);
}

#endif
