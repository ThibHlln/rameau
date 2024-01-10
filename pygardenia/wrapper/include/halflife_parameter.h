#include <nanobind/nanobind.h>

class CHalflifeParameter {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CHalflifeParameter(bool alloc);
        ~CHalflifeParameter();
        void setHalflife(float v);
        float getHalflife();
};