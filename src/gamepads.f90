! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! SDL owns device identity. Only the selected pad feeds the operator.
module gamepads
  use bindings
  implicit none
  type pad_unit
     type(c_ptr) :: ptr=c_null_ptr
     integer :: instance=0
     logical :: neutral=.false., down(36)=.false.,pulse(36)=.false.,rumble=.false.
     integer :: axis(6)=0
  end type
  type(pad_unit),allocatable :: units(:)
  integer :: current_pad=0,unmapped=0
  logical :: virtual_test=.false.
  logical :: pad_changed=.false.,lost_pad=.false.,refresh_pads=.false.
  interface
    logical(c_bool) function pad_IsJoystickVirtual(v0) bind(c,name="SDL_IsJoystickVirtual")
      import
      integer(c_int),value :: v0
    end function
    type(c_ptr) function pad_GetGamepads(v0) bind(c,name="SDL_GetGamepads")
      import
      integer(c_int) :: v0
    end function
    type(c_ptr) function pad_GetJoysticks(v0) bind(c,name="SDL_GetJoysticks")
      import
      integer(c_int) :: v0
    end function
    type(c_ptr) function pad_OpenGamepad(v0) bind(c,name="SDL_OpenGamepad")
      import
      integer(c_int),value :: v0
    end function
     subroutine pad_CloseGamepad(v0) bind(c,name="SDL_CloseGamepad")
      import
      type(c_ptr),value :: v0
    end subroutine
     subroutine pad_free(v0) bind(c,name="SDL_free")
      import
      type(c_ptr),value :: v0
    end subroutine
    type(c_ptr) function pad_GetGamepadName(v0) bind(c,name="SDL_GetGamepadName")
      import
      type(c_ptr),value :: v0
    end function
    integer(c_int) function pad_GetGamepadType(v0) bind(c,name="SDL_GetGamepadType")
      import
      type(c_ptr),value :: v0
    end function
    logical(c_bool) function pad_GamepadConnected(v0) bind(c,name="SDL_GamepadConnected")
      import
      type(c_ptr),value :: v0
    end function
    integer(c_int) function pad_GetGamepadButtonLabel(v0,v1) bind(c,name="SDL_GetGamepadButtonLabel")
      import
      type(c_ptr),value :: v0
      integer(c_int),value :: v1
    end function
    logical(c_bool) function pad_GetGamepadButton(v0,v1) bind(c,name="SDL_GetGamepadButton")
      import
      type(c_ptr),value :: v0
      integer(c_int),value :: v1
    end function
    integer(c_int16_t) function pad_GetGamepadAxis(v0,v1) bind(c,name="SDL_GetGamepadAxis")
      import
      type(c_ptr),value :: v0
      integer(c_int),value :: v1
    end function
    logical(c_bool) function pad_GamepadHasAxis(v0,v1) bind(c,name="SDL_GamepadHasAxis")
      import
      type(c_ptr),value :: v0
      integer(c_int),value :: v1
    end function
    logical(c_bool) function pad_GamepadHasButton(v0,v1) bind(c,name="SDL_GamepadHasButton")
      import
      type(c_ptr),value :: v0
      integer(c_int),value :: v1
    end function
    integer(c_int) function pad_GetGamepadPowerInfo(v0,v1) bind(c,name="SDL_GetGamepadPowerInfo")
      import
      type(c_ptr),value :: v0
      integer(c_int) :: v1
    end function
    integer(c_int) function pad_GetGamepadProperties(v0) bind(c,name="SDL_GetGamepadProperties")
      import
      type(c_ptr),value :: v0
    end function
    logical(c_bool) function pad_GetBooleanProperty(v0,v1,v2) bind(c,name="SDL_GetBooleanProperty")
      import
      integer(c_int),value :: v0
      character(c_char) :: v1(*)
      logical(c_bool),value :: v2
    end function
    logical(c_bool) function pad_RumbleGamepad(v0,v1,v2,v3) bind(c,name="SDL_RumbleGamepad")
      import
      type(c_ptr),value :: v0
      integer(c_int16_t),value :: v1
      integer(c_int16_t),value :: v2
      integer(c_int),value :: v3
    end function
    logical(c_bool) function pad_InitSubSystem(v0) bind(c,name="SDL_InitSubSystem")
      import
      integer(c_int),value :: v0
    end function
  end interface
contains
  subroutine buzz(power,ms)
    integer power,ms,x
    logical(c_bool) ok
    if(current_pad==0)return
    associate(d=>units(current_pad))
      if(.not.d%rumble)return
      x=tuning(16)*tuning(17)*power*3
      ok=pad_RumbleGamepad(d%ptr,int(x,c_int16_t),int(x/2,c_int16_t),ms)
    end associate
  end subroutine
  subroutine select_unit(i)
    integer i,j
    call buzz(0,0)
    current_pad=i;face_label=0;pad_changed=.true.
    if(i==0)return
    units(i)%neutral=.false.;units(i)%pulse=.false.
    do j=1,4
       face_label(j)=pad_GetGamepadButtonLabel(units(i)%ptr,j-1)
    enddo
  end subroutine
  subroutine discover_pads()
    type(c_ptr) p,h
    type(pad_unit),allocatable :: next(:)
    integer(c_int),pointer :: ids(:)
    integer n,m,i,j,k,sel,s
    refresh_pads=.false.
    if(.not.allocated(units))allocate(units(0))
    p=pad_GetJoysticks(m);call pad_free(p)
    p=pad_GetGamepads(n);unmapped=max(0,m-n)
    if(.not.c_associated(p))return
    call c_f_pointer(p,ids,[n])
    allocate(next(n),stat=s)
    if(s/=0)then
       call pad_free(p);return
    endif
    k=0;sel=0
    do i=1,n
       if(virtual_test)then
          if(.not.pad_IsJoystickVirtual(ids(i)))cycle
       endif
       j=findloc(units%instance,ids(i),dim=1)
       if(j>0)then
          k=k+1;next(k)=units(j)
          if(j==current_pad)sel=k
       else
          h=pad_OpenGamepad(ids(i))
          if(.not.c_associated(h))cycle
          k=k+1;next(k)%ptr=h;next(k)%instance=ids(i)
          next(k)%rumble=pad_GetBooleanProperty(pad_GetGamepadProperties(h),&
               'SDL.joystick.cap.rumble'//c_null_char,.false._c_bool)
       endif
    enddo
    do i=1,size(units)
       if(any(ids==units(i)%instance))cycle
       if(current_pad==i)then
          call buzz(0,0);lost_pad=.true.
       endif
       call pad_CloseGamepad(units(i)%ptr)
    enddo
    call pad_free(p)
    if(k==n)then
       call move_alloc(next,units)
    else
       units=next(:k)
    endif
    current_pad=sel
    if(sel==0)then
       call select_unit(min(1,k))
    else
       do j=1,4
          face_label(j)=pad_GetGamepadButtonLabel(units(sel)%ptr,j-1)
       enddo
    endif
  end subroutine
  subroutine pad_start(test_only)
    logical,optional :: test_only
    virtual_test=.false.
    if(present(test_only))virtual_test=test_only
    if(.not.allocated(units))allocate(units(0))
    if(pad_InitSubSystem(8192))call discover_pads
  end subroutine
  subroutine pad_finish()
    integer i
    call buzz(0,0)
    do i=1,size(units)
       call pad_CloseGamepad(units(i)%ptr)
    enddo
    deallocate(units);current_pad=0
  end subroutine
  subroutine pad_event(kind,id,which)
    integer kind,id,which,i
    ! Preserve brief taps which finish between two logical ticks.
    if(kind==int(z'651'))then
       i=findloc(units%instance,id,dim=1)
       if(i==0.or.which<0.or.which>=26)return
       if(units(i)%neutral)units(i)%pulse(which+1)=.true.
    else
       refresh_pads=.true.
    endif
  end subroutine
  pure logical function crossed(raw,was,high,low)
    integer,intent(in)::raw,high,low
    logical,intent(in)::was
    crossed=raw>=merge(high,low, .not.was)*32767/100
  end function
  subroutine sample_unit(d,b)
    type(pad_unit) d
    logical b(36)
    integer a(6),v(8),i
    do i=1,26
       b(i)=pad_GetGamepadButton(d%ptr,i-1)
    enddo
    do i=1,6
       d%axis(i)=pad_GetGamepadAxis(d%ptr,i-1)
    enddo
    a=d%axis
    if(tuning(11)>0)a(1:4)=a([3,4,1,2])
    if(tuning(9)>0)a([1,3])=-a([1,3])
    if(tuning(10)>0)a([2,4])=-a([2,4])
    v=[-a(1),a(1),-a(2),a(2),-a(3),a(3),-a(4),a(4)]
    do i=1,8
       b(26+i)=crossed(v(i),d%down(26+i),tuning(3),tuning(4)).and.v(i)>tuning(1+(i-1)/4)*32767/100
    enddo
    do i=5,6
       b(30+i)=crossed(a(i),d%down(30+i),tuning(5),tuning(6))
    enddo
    if(d%neutral)then
       b=b.or.d%pulse
    else
       if(.not.any(b))d%neutral=.true.
       b=.false.
    endif
    d%pulse=.false.
    if(tuning(19)==1)b([10,11,35,36])=b([11,10,36,35])
    d%down=b
  end subroutine
end module
