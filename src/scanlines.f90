! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Fixed pool of SDL threads, exclusively for disjoint bands of one optical
! pass. No SDL video or gameplay calls on the workers. Caller does band 0.
module scanlines
  use iso_c_binding
  implicit none
  private
  public :: scan_rows,finish_rows,workers,serial_rows
  integer,parameter :: cap=3
  integer :: workers=0
  integer(c_int),target :: number(cap)
  type(c_ptr) :: wake(cap),done(cap),handles(cap)
  logical :: ending=.false.,serial_rows=.false.
  abstract interface
     recursive subroutine draw_band(i,n)
       integer,intent(in)::i,n
     end subroutine
  end interface
  procedure(draw_band),pointer :: current=>null()
  interface
     integer(c_int) function cores() bind(c,name='SDL_GetNumLogicalCPUCores')
       import
     end function
     function sem(n) result(p) bind(c,name='SDL_CreateSemaphore')
       import
       integer(c_int),value :: n
       type(c_ptr) p
     end function
     subroutine take(p) bind(c,name='SDL_WaitSemaphore')
       import
       type(c_ptr),value::p
     end subroutine
     subroutine give(p) bind(c,name='SDL_SignalSemaphore')
       import
       type(c_ptr),value::p
     end subroutine
     subroutine drop(p) bind(c,name='SDL_DestroySemaphore')
       import
       type(c_ptr),value::p
     end subroutine
     function launch(fn,label,data,first,last) result(p) bind(c,name='SDL_CreateThreadRuntime')
       import
       type(c_funptr),value::fn,first,last
       type(c_ptr),value::data
       character(c_char)::label(*)
       type(c_ptr) p
     end function
     subroutine join_thread(p,status) bind(c,name='SDL_WaitThread')
       import
       type(c_ptr),value::p,status
     end subroutine
#ifdef PUNCHCARD_WINDOWS
     ! UCRT entry points supplied to SDL on Windows as in SDL_thread.h.
     function begin_crt(a,b,fn,d,flags,id) result(t) bind(c,name='_beginthreadex')
       import
       type(c_ptr),value::a,d,id
       integer(c_int),value::b,flags
       type(c_funptr),value::fn
       integer(c_intptr_t) t
     end function
     subroutine end_crt(code) bind(c,name='_endthreadex')
       import
       integer(c_int),value::code
     end subroutine
#endif
  end interface
contains
  recursive integer(c_int) function run(data) bind(c)
    type(c_ptr),value::data
    integer(c_int),pointer::id
    call c_f_pointer(data,id)
    do
       call take(wake(id))
       if(ending)exit
       call current(id,workers+1)
       call give(done(id))
    enddo
    run=0
  end function
  subroutine start_rows
    type(c_funptr) first,last
    integer i
#ifdef PUNCHCARD_WINDOWS
    first=c_funloc(begin_crt);last=c_funloc(end_crt)
#else
    first=c_null_funptr;last=c_null_funptr
#endif
    ending=.false.
    do i=1,min(cores()-1,cap)
       number(i)=i
       wake(i)=sem(0);done(i)=sem(0)
       handles(i)=c_null_ptr
       if(c_associated(wake(i)).and.c_associated(done(i)))&
          handles(i)=launch(c_funloc(run),'Phosphor'//c_null_char,c_loc(number(i)),first,last)
       if(.not.c_associated(handles(i)))then
          if(c_associated(wake(i)))call drop(wake(i))
          if(c_associated(done(i)))call drop(done(i))
          exit
       endif
       workers=i
    enddo
  end subroutine
  subroutine scan_rows(paint_band)
    procedure(draw_band) paint_band
    integer i
    if(serial_rows)then
       call paint_band(0,1);return
    endif
    if(workers==0)call start_rows
    current=>paint_band
    do i=1,workers
       call give(wake(i))
    enddo
    call paint_band(0,workers+1)
    do i=1,workers
       call take(done(i))
    enddo
    nullify(current)
  end subroutine
  subroutine finish_rows
    integer i
    ending=.true.
    do i=1,workers
       call give(wake(i))
       call join_thread(handles(i),c_null_ptr)
       call drop(wake(i));call drop(done(i))
    enddo
    workers=0
  end subroutine
end module
