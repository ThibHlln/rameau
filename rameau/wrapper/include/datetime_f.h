#ifndef CDATETIME_F
#define CDATETIME_F
#include <nanobind/stl/map.h>
#include <nanobind/stl/string.h>

using datetime = std::map<std::string, int>;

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