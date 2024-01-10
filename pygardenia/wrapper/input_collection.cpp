#include <nanobind/nanobind.h>
#include "input_collection.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void input_collection_alloc(void *ptr);
extern "C" void input_collection_dealloc(void *ptr);
extern "C" void input_collection_get_rainfall(void *ptr, void *ptr1);
extern "C" void input_collection_set_rainfall(void *ptr, void *ptr1);
extern "C" void input_collection_get_pet(void *ptr, void *ptr1);
extern "C" void input_collection_set_pet(void *ptr, void *ptr1);
extern "C" void input_collection_get_snow(void *ptr, void *ptr1);
extern "C" void input_collection_set_snow(void *ptr, void *ptr1);
extern "C" void input_collection_get_temperature(void *ptr, void *ptr1);
extern "C" void input_collection_set_temperature(void *ptr, void *ptr1);
extern "C" void input_collection_get_riverobs(void *ptr, void *ptr1);
extern "C" void input_collection_set_riverobs(void *ptr, void *ptr1);
extern "C" void input_collection_get_riverpumping(void *ptr, void *ptr1);
extern "C" void input_collection_set_riverpumping(void *ptr, void *ptr1);
extern "C" void input_collection_get_groundwaterobs(void *ptr, void *ptr1);
extern "C" void input_collection_set_groundwaterobs(void *ptr, void *ptr1);
extern "C" void input_collection_get_groundwaterpumping(void *ptr, void *ptr1);
extern "C" void input_collection_set_groundwaterpumping(void *ptr, void *ptr1);
extern "C" void input_collection_get_input_format(void *ptr, void *ptr1);
extern "C" void input_collection_set_input_format(void *ptr, void *ptr1);
extern "C" void input_collection_set_filenames(void *ptr, void *ptr1);
extern "C" void input_collection_get_filenames(void *ptr, void *ptr1);
//extern "C" void input_collection_allocate_all_meteo_inputs(void *ptr);
extern "C" void input_collection_read_data_from_files(void *ptr);
extern "C" void input_collection_get_error(void *ptr, void *ptr1);

CInputCollection::CInputCollection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        input_collection_alloc(&_ptr);
    }
}

CInputCollection::~CInputCollection() {
    if (_alloc) {
        input_collection_dealloc(&_ptr);
    }
}

void CInputCollection::setRainfall(CInput &v) {
    input_collection_set_rainfall(&_ptr, &v._ptr);
}

CInput CInputCollection::getRainfall() {
    CInput v(false);
    input_collection_get_rainfall(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setPET(CInput &v) {
    input_collection_set_pet(&_ptr, &v._ptr);
}

CInput CInputCollection::getPET() {
    CInput v(false);
    input_collection_get_pet(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setSnow(CInput &v) {
    input_collection_set_snow(&_ptr, &v._ptr);
}

CInput CInputCollection::getSnow() {
    CInput v(false);
    input_collection_get_snow(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setTemperature(CInput &v) {
    input_collection_set_temperature(&_ptr, &v._ptr);
}

CInput CInputCollection::getTemperature() {
    CInput v(false);
    input_collection_get_temperature(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setRiverobs(CInput &v) {
    input_collection_set_riverobs(&_ptr, &v._ptr);
}

CInput CInputCollection::getRiverobs() {
    CInput v(false);
    input_collection_get_riverobs(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setGroundwaterobs(CInput &v) {
    input_collection_set_groundwaterobs(&_ptr, &v._ptr);
}

CInput CInputCollection::getGroundwaterobs() {
    CInput v(false);
    input_collection_get_groundwaterobs(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setRiverpumping(CInput &v) {
    input_collection_set_riverpumping(&_ptr, &v._ptr);
}

CInput CInputCollection::getRiverpumping() {
    CInput v(false);
    input_collection_get_riverpumping(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setGroundwaterpumping(CInput &v) {
    input_collection_set_groundwaterpumping(&_ptr, &v._ptr);
}

CInput CInputCollection::getGroundwaterpumping() {
    CInput v(false);
    input_collection_get_groundwaterpumping(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setInputFormat(CInputFormat &v) {
    input_collection_set_input_format(&_ptr, &v._ptr);
}

CInputFormat CInputCollection::getInputFormat() {
    CInputFormat v(false);
    input_collection_get_input_format(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setFiles(CFiles &v) {
    input_collection_set_filenames(&_ptr, &v._ptr);
}

CFiles CInputCollection::getFiles() {
    CFiles v(false);
    input_collection_get_filenames(&_ptr, &v._ptr);
    return v;
}

CErrorType CInputCollection::read_data_from_files() {
    input_collection_read_data_from_files(&_ptr);
    CErrorType e(false);
    input_collection_get_error(&_ptr, &e._ptr);
    return e;
}

void init_input_collection(nb::module_ &m) {
    nb::class_<CInputCollection>(m, "CInputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("from_files", &CInputCollection::read_data_from_files)
        .def("getRainfall", &CInputCollection::getRainfall)
        .def("setRainfall", &CInputCollection::setRainfall)
        .def("getPET", &CInputCollection::getPET)
        .def("setPET", &CInputCollection::setPET)
        .def("getTemperature", &CInputCollection::getTemperature)
        .def("setTemperature", &CInputCollection::setTemperature)
        .def("getSnow", &CInputCollection::getSnow)
        .def("setSnow", &CInputCollection::setSnow)
        .def("getRiverobs", &CInputCollection::getRiverobs)
        .def("setRiverobs", &CInputCollection::setRiverobs)
        .def("getRiverpumping", &CInputCollection::getRiverpumping)
        .def("setRiverpumping", &CInputCollection::setRiverpumping)
        .def("getGroundwaterobs", &CInputCollection::getGroundwaterobs)
        .def("setGroundwaterobs", &CInputCollection::setGroundwaterobs)
        .def("getGroundwaterpumping", &CInputCollection::getGroundwaterpumping)
        .def("setGroundwaterpumping", &CInputCollection::setGroundwaterpumping)
        .def("getInputFormat", &CInputCollection::getInputFormat)
        .def("setInputFormat", &CInputCollection::setInputFormat)
        .def("getFiles", &CInputCollection::getFiles)
        .def("setFiles", &CInputCollection::setFiles);
}