#ifndef MI_GAMMA_HPP
#define MI_GAMMA_HPP

#include <stan/math/prim/prob/gamma_lpdf.hpp>
#include <stan/math/prim/prob/gamma_cdf.hpp>
#include <stan/math/prim/prob/gamma_rng.hpp>

#include "./mi_rng.hpp"

// Parameterized by shape alpha and rate beta, as in Stan.
inline double mi_gamma_lpdf(double y, double alpha, double beta) {
  try {
    return stan::math::gamma_lpdf(y, alpha, beta);
  }
  catch (std::domain_error &e) {
    stan::math::gamma_lpdf(0.1, alpha, beta);
    return -static_cast<double>(INFINITY);
  }
}

inline double mi_gamma_cdf(double y, double alpha, double beta) {
  try {
    return stan::math::gamma_cdf(y, alpha, beta);
  }
  catch (std::domain_error &e) {
    stan::math::gamma_cdf(0.1, alpha, beta);
    return 0.;
  }
}

inline double mi_gamma_rng(double alpha, double beta, mi_rng &rng) {
  return stan::math::gamma_rng(alpha, beta, rng);
}

#endif
