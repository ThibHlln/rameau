#include <nanobind/nanobind.h>
#include "error_type.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void error_type_alloc(void *ptr);
extern "C" void error_type_dealloc(void *ptr);
extern "C" void error_type_set_stat(void *ptr, int *val);
extern "C" void error_type_get_stat(void *ptr, int *val);
extern "C" void error_type_get_message_size(void *ptr, int *d);
extern "C" void error_type_get_message(void *ptr, char *val, int *d);
extern "C" void error_type_set_message(void *ptr, char *val, int *d);

CErrorType::CErrorType(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        error_type_alloc(&_ptr);
    }
}

CErrorType::~CErrorType() {
    if (_alloc) {
        error_type_dealloc(&_ptr);
    }
}

void CErrorType::setStat(int &v) {
    error_type_set_stat(&_ptr, &v);
}

int CErrorType::getStat() {
    int v;
    if (_ptr != nullptr) {
        error_type_get_stat(&_ptr, &v);
    } else {
        v = 0;
    }
    return v;
}

void CErrorType::setMessage(std::string &s) {
    char* v = s.data();
    int d = s.size();
    error_type_set_message(&_ptr, v, &d);
}

std::string CErrorType::getMessage() {
    int d;
    error_type_get_message_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    error_type_get_message(&_ptr, v, &d);
    s = v; // Conversion 
    return s;
}

void init_error_type(nb::module_ &m) {
    nb::class_<CErrorType>(m, "CErrorType")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStat", &CErrorType::getStat)
        .def("setStat", &CErrorType::setStat)
        .def("getMessage", &CErrorType::getMessage)
        .def("setMessage", &CErrorType::setMessage);
}