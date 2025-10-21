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
module mod_ridge_regression
    use stdlib_linalg, only: lstsq

    implicit none

    public

    type :: variable
        real, allocatable :: value(:)
        real :: mean
        real :: std
    end type

    type :: ridge_regression
        type(variable), allocatable :: x(:)
        type(variable) :: ys
        type(variable) :: y
        real, allocatable :: s(:)
    contains
        procedure :: regression
        procedure :: regression_lstsq
        procedure :: quasi_newton_ridge
        procedure :: func
        procedure :: standardize
        procedure :: destandardize
        procedure :: compute_mse
        procedure :: prediction
        procedure :: k_fold_cross_validation
    end type

contains

    subroutine regression_lstsq(self)
        class(ridge_regression), intent(inout) :: self

        real, allocatable :: X(:, :)
        real, allocatable :: b(:)

        integer :: m, n
        integer :: i, j

        m = size(self%x(1)%value) ! Dimension temporelle
        n = size(self%x) ! Nombre de variables explicatives

        allocate(X(m, n))
        allocate(b(n))

        do i = 1, m
            do j = 1, n
                X(i, j) = self%x(j)%value(i)
            end do
        end do

        self%s = lstsq(X, self%y%value)
    end subroutine 

    subroutine regression(self, alpha, coef)
        class(ridge_regression), intent(inout) :: self

        real, intent(in) :: alpha
        real, intent(out) :: coef(:)

        real, allocatable :: a(:, :)
        real, allocatable :: identity(:, :)
        real, allocatable :: at(:, :)
        real, allocatable :: ata(:, :)
        real, allocatable :: aa(:, :)
        real, allocatable :: l(:, :)
        real, allocatable :: lt(:, :)
        real, allocatable :: rhs(:)
        real, allocatable :: s1(:)

        integer :: i, j 
        integer :: n, m

        m = size(self%x(1)%value)
        n = size(self%x)

        allocate(a(m, n))
        allocate(at(n, m))
        allocate(ata(n, n))
        allocate(aa(n, n))
        allocate(l(n, n))
        allocate(lt(n, n))
        allocate(rhs(n))
        allocate(identity(n, n))
        allocate(s1(n))

        do i = 1, m
            do j = 1, n
                a(i, j) = self%x(j)%value(i)
            enddo
        enddo

        identity(:, :) = 0
        do i = 1, n
            identity(i, i) = alpha
        enddo

        at = transpose(a)
        ata = matmul(at, a)
        aa = matmul(identity, identity)
        aa = ata + aa

        call cholesky_decomposition(aa, l)

        lt = transpose(l)
        rhs = matmul(at, self%y%value)

        call solve_linear_mat_inftri(l, rhs, s1)
        call solve_linear_mat_inftri(lt, s1, coef)

    end subroutine regression

    subroutine prediction(self)
        class(ridge_regression), intent(inout) :: self

        integer :: i

        self%ys%value = 0.0
        do i = 1, size(self%x)
            self%ys%value = self%ys%value + self%x(i)%value(:) * self%s(i)
        enddo
    end subroutine

    subroutine compute_mse(self, mse)
        class(ridge_regression), intent(inout) :: self
        real, intent(out) :: mse

        mse = sum((self%y%value - self%ys%value)**2) / size(self%y%value)
    end subroutine

    subroutine func(self, lambda, mse)
        class(ridge_regression), intent(inout) :: self
        real, intent(in) :: lambda
        real, intent(out) :: mse

        call self%regression(lambda, self%s)
        call self%prediction()
        call self%compute_mse(mse)
    end subroutine func

    subroutine k_fold_cross_validation(self, r1)
        class(ridge_regression), intent(inout) :: self
        real, intent(out) :: r1

        type(ridge_regression) :: ro
        real, allocatable :: l(:)
        real, allocatable :: r(:)
        real, allocatable :: pi(:, :)
        integer :: i, ii, i2, j

        integer :: p
        integer :: n, n2
        integer :: kfold_size
        integer :: s, e

        ! Size of observations
        n = size(self%y%value)
        p = 11

        allocate(r(p))
        allocate(l(p))
        l = [(0.5 * (i - 1), i=1, p)]

        kfold_size = 10
        n2 = floor(real(n) / kfold_size)
        allocate(pi(n, p))

        ! Loop over set of observations
        do i = 1, kfold_size
            s = n - (min(i * n2, n) - (i - 1) * n2)
            allocate(ro%y%value(s))
            allocate(ro%x(size(self%x)))
            do j = 1, size(self%x)
                allocate(ro%x(j)%value(s))
            enddo

            ii = 1
            s = (i - 1) * n2 + 1
            e = min(i * n2, n)
            do i2 = 1, n
                if ((i2 >= s) .and. (i2 <= e)) then
                    ! we exclude observations
                    cycle
                else
                    ro%y%value(ii) = self%y%value(i2)
                    do j = 1, size(self%x)
                        ro%x(j)%value(ii) = self%x(j)%value(i2)
                    enddo
                    ii = ii + 1
                endif
            enddo
            ! loop over all possible values of lambda
            do i2 = 1, p
                ! regressions with excluded observation
                call ro%regression(l(i2), self%s)
                ! prediction of the excluded observation 
                call self%prediction()
                pi(s:e, i2) = self%ys%value(s:e)
            enddo

            deallocate(ro%y%value)
            deallocate(ro%x)
        enddo

        ! MSE of the predictions
        do i2 = 1, p
            r(i2) = sum((self%y%value - pi(:, i2))**2) / n
        enddo

        i = minloc(r, dim=1)
        call self%func(l(i), r1)
    end subroutine

    subroutine quasi_newton_ridge(self, lstart, h, maxit, r1)
        class(ridge_regression), intent(inout) :: self
        real, intent(in) :: lstart
        real, intent(in) :: h
        integer, intent(in) :: maxit
        real, intent(out) :: r1

        real :: lambda0, lambda1, lambda2
        real :: r0
        real :: df0, df1

        integer :: i

        lambda0 = lstart
        lambda1 = lambda0 + h
        lambda2 = lambda0
        do i = 1, maxit
            ! f'(x_k)
            call self%func(lambda1 - h / 2., r0)
            call self%func(lambda1 + h / 2., r1)
            df1 = (r1 - r0) / h
            ! f'(x_k-1)
            call self%func(lambda0 - h / 2., r0)
            call self%func(lambda0 + h / 2., r1)
            df0 = (r1 - r0) / h
            if (abs(df0 - df1) < 1e-6) then
                exit
            endif
            if ((lambda1 - lambda0) / (df1 - df0) < 0 ) then
                lambda0 = lambda0 + h
                lambda1 = lambda0 + h
                cycle
            endif
            lambda2 = lambda1 - df1 * (lambda1 - lambda0) / (df1 - df0)
            lambda0 = lambda1
            lambda1 = lambda2
        enddo
        call self%func(lambda2, r1)
    end subroutine quasi_newton_ridge

    subroutine standardize(self)
        class(ridge_regression), intent(inout) :: self

        integer :: i

        call normalize(self%y)
        do i = 1, size(self%x)
            call normalize(self%x(i))
        enddo
    end subroutine standardize

    subroutine destandardize(self)
        class(ridge_regression), intent(inout) :: self
        
        integer :: i, j

        do i = 1, size(self%s)
            if (self%x(i)%std /= 0) then
                self%s(i) = self%y%std / self%x(i)%std * self%s(i)
            endif
        enddo

        do i = 1, size(self%s)
            if (self%x(i)%std == 0) then
                self%s(i) = self%y%mean + self%s(i)*self%y%std
                do j = 1, size(self%s) 
                    if (self%x(j)%std /= 0) then
                        self%s(i) = self%s(i) - self%s(j) * self%x(j)%mean
                    endif
                enddo
            endif
        enddo

    end subroutine destandardize

    subroutine normalize(val)
        type(Variable), intent(inout) :: val

        val%mean = sum(val%value) / size(val%value)
        val%std = sqrt(sum((val%value - val%mean) ** 2) / size(val%value))
        if (val%std /= 0) then
            val%value = (val%value - val%mean) / val%std
        endif
    end subroutine normalize

    subroutine solve_linear_mat_inftri(a, b, coef)
        real, intent(in) :: a(:, :)
        real, intent(in) :: b(:)
        real, intent(out) :: coef(:)

        integer :: i

        coef(1) = b(1) / a(1, 1)
        do i = 2, size(a, dim=1)
            coef(i) = (b(i) - sum(a(i, 1:i-1) * coef(1:i-1))) / a( i, i)
        enddo
    end subroutine

    subroutine cholesky_decomposition(a, l)
        real, intent(in) :: a(:, :)
        real, intent(out) :: l(: ,:)

        integer :: n
        real :: tmp
        integer :: i, k

        n = size(a, dim=1)

        l = 0.0

        l(1, 1) = sqrt(a(1, 1))

        do i = 2, n
            l(i, 1) = a(i, 1) / l(1, 1)
        enddo
        do k = 2, n-1 
            l(k, k) = sqrt(a(k, k) - sum(l(k, 1:k-1)**2))
            do i = k + 1, n
                tmp = 1. / l(k, k)
                l(i, k) = tmp * (a(i, k) - sum(l(i, 1:k-1) * l(k, 1:k-1)))
            enddo
        enddo
        l(n, n) = sqrt(a(n, n) - sum(l(n, 1:n-1)**2))

    end subroutine cholesky_decomposition
end module mod_ridge_regression
