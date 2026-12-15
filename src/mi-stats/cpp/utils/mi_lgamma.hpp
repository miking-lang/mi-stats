#ifndef MI_LGAMMA_HPP
#define MI_LGAMMA_HPP

#include <stan/math/prim/fun/lgamma.hpp>

inline double mi_lgamma(double x) {
  return stan::math::lgamma(x);
}

#endif
