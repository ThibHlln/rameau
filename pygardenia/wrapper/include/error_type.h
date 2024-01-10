#ifndef CERRORTYPE
#define CERRORTYPE
#include <nanobind/stl/string.h>

class CErrorType {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CErrorType(bool alloc);
        ~CErrorType();
        void setStat(int &v);
        int getStat();
        void setMessage(std::string &s);
        std::string getMessage();
};
#endif