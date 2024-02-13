#include <nanobind/nanobind.h>
#include "datetime_f.h"

class CForecastParameter {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CForecastParameter(bool alloc);
        ~CForecastParameter();
        void setHalflife(float v);
        float getHalflife();
        void setKalmanDate(datetime &v);
        datetime getKalmanDate();
};