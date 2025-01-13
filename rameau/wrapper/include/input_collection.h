/*
Copyright 2025, BRGM

This file is part of Rameau.

Rameau is free software: you can redistribute it and/or modify it under the
terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with
Rameau. If not, see <https://www.gnu.org/licenses/>.
*/
#ifndef CINPUTCOLLECTION
#define CINPUTCOLLECTION
#include "input.h"
#include "files.h"
#include "input_format.h"
#include "error_type.h"

class CInputCollection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CInputCollection(bool alloc);
        ~CInputCollection();
        void setInput(CInput &v, int id);
        CInput getInput(int id);
        void setInputFormat(CInputFormat &v);
        CInputFormat getInputFormat();
        void setFiles(CFiles &v);
        CFiles getFiles();
        CErrorType read_data_from_files();
};
#endif