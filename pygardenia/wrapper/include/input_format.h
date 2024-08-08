#ifndef CINPUTFORMAT
#define CINPUTFORMAT
#include "datetime_f.h"
#include <nanobind/stl/chrono.h>

using namespace std::chrono;

class CInputFormat {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CInputFormat(bool alloc);
        ~CInputFormat();
        void setMeteoFiles(bool &v);
        bool getMeteoFiles();
        void setStartingDate(datetime &v);
        datetime getStartingDate();
        void setTstep(duration<int> &v);
        duration<int> getTstep();
};
#endif