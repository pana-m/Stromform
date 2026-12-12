#ifndef SF_MATH_H
#define SF_MATH_H
#include <stdbool.h>
// Decimal separator may be a comma or a point. Percent divides a value by 100.
bool SFEvaluate(const char *expression, double *result);
bool SFScientific(const char *expression, bool degrees, double *result);
bool SFFraction(double value, long long *numerator, long long *denominator);
#endif
