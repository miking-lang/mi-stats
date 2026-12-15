#ifndef MI_BINOMIAL_COEFFICIENT_LOG_HPP
#define MI_BINOMIAL_COEFFICIENT_LOG_HPP

#include <stan/math/prim/fun/binomial_coefficient_log.hpp>

// log (n choose k); throws for arguments outside Stan's domain.
inline double mi_binomial_coefficient_log(int n, int k) {
  return stan::math::binomial_coefficient_log(n, k);
}

#endif
