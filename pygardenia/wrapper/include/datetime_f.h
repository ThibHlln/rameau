#ifndef DATETIME_F
#define DATETIME_F
#include "my_chrono.h"

using namespace std::chrono;

using datetime = time_point<system_clock, seconds>;

class CDatetime_f {
    public:
        void *_ptr;
        bool _alloc;
        CDatetime_f(bool alloc);
        ~CDatetime_f();
        datetime getDatetime();
        void setDatetime(datetime &tp);
};
#endif