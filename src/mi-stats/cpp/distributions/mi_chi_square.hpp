#ifndef MI_CHI_SQUARE_HPP
#define MI_CHI_SQUARE_HPP

#include <stan/math/prim/prob/chi_square_lpdf.hpp>
#include <stan/math/prim/prob/chi_square_cdf.hpp>
#include <stan/math/prim/prob/chi_square_rng.hpp>

#include "./mi_rng.hpp"

// Parameterized by degrees of freedom nu, as in Stan.
inline double mi_chi_square_lpdf(double y, double nu) {
  try {
    return stan::math::chi_square_lpdf(y, nu);
  }
  catch (std::domain_error &e) {
    stan::math::chi_square_lpdf(0.5, nu);
    return -static_cast<double>(INFINITY);
  }
}

inline double mi_chi_square_cdf(double y, double nu) {
  try {
    return stan::math::chi_square_cdf(y, nu);
  }
  catch (std::domain_error &e) {
    stan::math::chi_square_cdf(0.5, nu);
    return 0.;
  }
}

inline double mi_chi_square_rng(double nu, mi_rng &rng) {
  return stan::math::chi_square_rng(nu, rng);
}

#endif
