#include <nanobind/nanobind.h>
#include <nanobind/stl/string.h>
#include "files.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void files_alloc(void *ptr);
extern "C" void files_dealloc(void *ptr);
extern "C" void files_get_rainfall_size(void *ptr, int *l);
extern "C" void files_get_rainfall(void *ptr, char *val, int *l);
extern "C" void files_set_rainfall(void *ptr, char *val, int *l);
extern "C" void files_get_pet_size(void *ptr, int *l);
extern "C" void files_get_pet(void *ptr, char *val, int *l);
extern "C" void files_set_pet(void *ptr, char *val, int *l);
extern "C" void files_get_snow_size(void *ptr, int *l);
extern "C" void files_get_snow(void *ptr, char *val, int *l);
extern "C" void files_set_snow(void *ptr, char *val, int *l);
extern "C" void files_get_temperature_size(void *ptr, int *l);
extern "C" void files_get_temperature(void *ptr, char *val, int *l);
extern "C" void files_set_temperature(void *ptr, char *val, int *l);
extern "C" void files_get_tree_size(void *ptr, int *l);
extern "C" void files_get_tree(void *ptr, char *val, int *l);
extern "C" void files_set_tree(void *ptr, char *val, int *l);
extern "C" void files_get_riverobs_size(void *ptr, int *l);
extern "C" void files_get_riverobs(void *ptr, char *val, int *l);
extern "C" void files_set_riverobs(void *ptr, char *val, int *l);
extern "C" void files_get_riverpumping_size(void *ptr, int *l);
extern "C" void files_get_riverpumping(void *ptr, char *val, int *l);
extern "C" void files_set_riverpumping(void *ptr, char *val, int *l);
extern "C" void files_get_groundwaterobs_size(void *ptr, int *l);
extern "C" void files_get_groundwaterobs(void *ptr, char *val, int *l);
extern "C" void files_set_groundwaterobs(void *ptr, char *val, int *l);
extern "C" void files_get_groundwaterpumping_size(void *ptr, int *l);
extern "C" void files_get_groundwaterpumping(void *ptr, char *val, int *l);
extern "C" void files_set_groundwaterpumping(void *ptr, char *val, int *l);
extern "C" void files_get_states_size(void *ptr, int *l);
extern "C" void files_get_states(void *ptr, char *val, int *l);
extern "C" void files_set_states(void *ptr, char *val, int *l);

CFiles::CFiles(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        files_alloc(&_ptr);
    }
}

CFiles::~CFiles() {
    if (_alloc) {
        files_dealloc(&_ptr);
    }
}

void CFiles::setRainfall(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_rainfall(&_ptr, v, &d);
}

std::string CFiles::getRainfall() {
    int d;
    files_get_rainfall_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_rainfall(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setPet(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_pet(&_ptr, v, &d);
}

std::string CFiles::getPet() {
    int d;
    files_get_pet_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_pet(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setSnow(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_snow(&_ptr, v, &d);
}

std::string CFiles::getSnow() {
    int d;
    files_get_snow_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_snow(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setTemperature(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_temperature(&_ptr, v, &d);
}

std::string CFiles::getTemperature() {
    int d;
    files_get_temperature_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_temperature(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setRiverobs(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_riverobs(&_ptr, v, &d);
}

std::string CFiles::getRiverobs() {
    int d;
    files_get_riverobs_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_riverobs(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setRiverpumping(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_riverpumping(&_ptr, v, &d);
}

std::string CFiles::getRiverpumping() {
    int d;
    files_get_riverpumping_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_riverpumping(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setGroundwaterobs(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_groundwaterobs(&_ptr, v, &d);
}

std::string CFiles::getGroundwaterobs() {
    int d;
    files_get_groundwaterobs_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_groundwaterobs(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setGroundwaterpumping(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_groundwaterpumping(&_ptr, v, &d);
}

std::string CFiles::getGroundwaterpumping() {
    int d;
    files_get_groundwaterpumping_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_groundwaterpumping(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setTree(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_tree(&_ptr, v, &d);
}

std::string CFiles::getTree() {
    int d;
    files_get_tree_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_tree(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void CFiles::setStates(std::string &s) {
    int d = s.length();
    char* v = s.data();
    files_set_states(&_ptr, v, &d);
}

std::string CFiles::getStates() {
    int d;
    files_get_states_size(&_ptr, &d);
    char* v = (char *)malloc((d + 1) * sizeof(char));
    files_get_states(&_ptr, v, &d);
    std::string s = v;
    free(v);
    return s;
}

void init_files(nb::module_ &m) {
    nb::class_<CFiles>(m, "CFiles")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("rainfall",
            [](CFiles &t) { return t.getRainfall(); },
            [](CFiles &t, std::string v) { t.setRainfall(v); }
        )
        .def_prop_rw("pet",
            [](CFiles &t) { return t.getPet(); },
            [](CFiles &t, std::string v) { t.setPet(v); }
        )
        .def_prop_rw("temperature",
            [](CFiles &t) { return t.getTemperature(); },
            [](CFiles &t, std::string v) { t.setTemperature(v); }
        )
        .def_prop_rw("snow",
            [](CFiles &t) { return t.getSnow(); },
            [](CFiles &t, std::string v) { t.setSnow(v); }
        )
        .def_prop_rw("tree",
            [](CFiles &t) { return t.getTree(); },
            [](CFiles &t, std::string v) { t.setTree(v); }
        )
        .def_prop_rw("riverobs",
            [](CFiles &t) { return t.getRiverobs(); },
            [](CFiles &t, std::string v) { t.setRiverobs(v); }
        )
        .def_prop_rw("riverpumping",
            [](CFiles &t) { return t.getRiverpumping(); },
            [](CFiles &t, std::string v) { t.setRiverpumping(v); }
        )
        .def_prop_rw("groundwaterobs",
            [](CFiles &t) { return t.getGroundwaterobs(); },
            [](CFiles &t, std::string v) { t.setGroundwaterobs(v); }
        )
        .def_prop_rw("groundwaterpumping",
            [](CFiles &t) { return t.getGroundwaterpumping(); },
            [](CFiles &t, std::string v) { t.setGroundwaterpumping(v); }
        )
        .def_prop_rw("states",
            [](CFiles &t) { return t.getStates(); },
            [](CFiles &t, std::string v) { t.setStates(v); }
        );
}