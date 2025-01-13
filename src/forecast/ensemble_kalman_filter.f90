! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
module mod_ensemble_kalman_filter
    use mod_states
    use mod_matinv
    use random

    implicit none

    type :: ensemble_kalman_filter
        real, allocatable :: cross_correlation(:, :)
        real, allocatable :: correlation_obs(:, :)
        real, allocatable :: e_observation(:, :)
        real, allocatable :: k(:, :)
    contains
        procedure :: allocate_model
        procedure :: analysis
        procedure :: error_forecast
        procedure :: compute_k
    end type

contains

    subroutine allocate_model(self, nstate, nobs)
        class(ensemble_kalman_filter), intent(inout) :: self
        integer, intent(in) :: nstate, nobs

        if (allocated(self%cross_correlation)) deallocate(self%cross_correlation)
        allocate(self%cross_correlation(nstate, nobs))
        self%cross_correlation = 0.0

        if (allocated(self%correlation_obs)) deallocate(self%correlation_obs)
        allocate(self%correlation_obs(nobs, nobs))
        self%correlation_obs = 0.0

        if (allocated(self%k)) deallocate(self%k)
        allocate(self%k(nstate, nobs))
        self%k = 0.0

        if (allocated(self%e_observation)) deallocate(self%e_observation)
        allocate(self%e_observation(nobs, nobs))
        self%e_observation = 0.0
    end subroutine

    subroutine perturb_states(nstate, cov, x)
        integer, intent(in) :: nstate
        real, intent(in) :: cov(:, :)
        real, allocatable, intent(out) :: x(:)

        integer i, j
        real, allocatable :: zeros(:)
        real, allocatable :: d(:)
        real, allocatable :: f(:)
        integer :: ier

        allocate(zeros(nstate))
        allocate(d(nstate*(nstate + 1)/2))
        allocate(f(nstate*(nstate + 1)/2))
        allocate(x(nstate))

        zeros = 0.0
        do i = 1, nstate
            do j = i, nstate
                d(j*(j-1)/2 + i) = cov(i, j)
            enddo
        enddo
        call random_mvnorm(nstate, zeros, d, f, .true., x, ier)
    end subroutine

    subroutine error_forecast(self, estates, eobs)
        class(ensemble_kalman_filter), intent(inout) :: self
        real, intent(in) :: estates(:, :)
        real, intent(in) :: eobs(:, :)

        integer :: nstate
        integer :: nobs
        integer :: nens
        real, allocatable :: smean(:)
        real, allocatable :: omean(:)
        integer :: i
        real, allocatable :: estates2(:, :)
        real, allocatable :: tmp(:, :, :)
        real, allocatable :: eobs2(:, :)
        real, allocatable :: tmp2(:, :, :)

        nens = size(estates, dim=2)
        nstate = size(estates, dim=1)
        nobs = size(eobs, dim=1)
        allocate(smean(nstate))
        allocate(omean(nobs))
        allocate(estates2(nstate, nens))
        allocate(eobs2(nobs, nens))
        allocate(tmp(nstate, nobs, nens))
        allocate(tmp2(nobs, nobs, nens))

        smean = sum(estates, dim=2) / nens
        omean = sum(eobs, dim=2) / nens

        do i = 1, nens
            estates2(:, i) = estates(:, i) - smean
            eobs2(:, i) = eobs(:, i) - omean
            tmp(:, :, i) = matmul(estates2(:, i:i), transpose(eobs2(:, i:i)))
            tmp2(:, :, i) = matmul(eobs2(:, i:i), transpose(eobs2(:, i:i)))
        enddo

        self%cross_correlation = sum(tmp, dim=3) / (nens - 1)
        self%correlation_obs = sum(tmp2, dim=3) / (nens - 1)
    end subroutine

    subroutine compute_k(self)
        class(ensemble_kalman_filter), intent(inout) :: self

        real, allocatable :: tmp(:, :)

        allocate(tmp, source=self%correlation_obs)

        ! Kalman gain
        tmp = self%correlation_obs + self%e_observation

        ! Inverse of matrice
        if (size(tmp, dim=1) == 1) then
            tmp = matinv1(tmp)
        elseif (size(tmp, dim=1) == 2) then
            tmp = matinv2(tmp)
        endif

        self%k = matmul(self%cross_correlation, tmp)
    end subroutine

    subroutine analysis(self, obs, obs_model, x)
        class(ensemble_kalman_filter), intent(inout) :: self
        real, intent(in) :: obs(:)
        real, intent(in) :: obs_model(:)
        real, intent(inout) :: x(:)

        ! Analysis estimate
        x = x + matmul(self%k, obs - obs_model)
    end subroutine
end module