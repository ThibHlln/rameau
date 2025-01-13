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
class CMetricsWatertable {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CMetricsWatertable(bool alloc);
        ~CMetricsWatertable();
        void setNSE(float &v);
        float getNSE();
};

class CMetricsRiverflow {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CMetricsRiverflow(bool alloc);
        ~CMetricsRiverflow();
        float getNSE();
        float getKGE();
        float getKGE_2012();
        float getNSESqrt();
        float getKGESqrt();
        float getKGE_2012Sqrt();
        float getNSELog();
        float getKGELog();
        float getKGE_2012Log();
        float getRatio();
};