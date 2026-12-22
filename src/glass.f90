! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A constant camera aperture, a resizable drawing surface and the selected
! upload resolution are three different things. None enters the tick state.
module glass
  implicit none
  integer,target,save :: classic(0:511,0:287)
  integer,pointer,contiguous,save :: pic(:,:)=>null()
  integer,allocatable,target,save :: desk_pixels(:,:),expanded(:,:)
  integer,allocatable,save :: map_x(:)
  integer :: sw=512,sh=288,rw=512,rh=288,dock_x=0,dock_y=0,extra_x=0,extra_y=0
  integer :: cw=384,chh=168,trace_rows=4
  integer,parameter :: res_w(5)=[512,768,1024,1280,1920],res_h(5)=[288,432,576,720,1080]
  integer,parameter :: default_screen(6)=[1,3,1,1,1,1],choices(6)=[3,7,7,7,6,3]
  integer :: config(6)=default_screen,proposal(6)=default_screen,old_config(6)=default_screen
  integer :: display_row=1,remaining_s=0,screen_request=0,desktop_w=1024,desktop_h=576
  logical :: settings_open=.false.,preview_mode=.false.
  character(68) :: display_note=''
contains
  subroutine decode_screen(s)
    character(*) s
    integer i,k(6)
    config=default_screen
    if(len(s)/=7)return
    if(s(1:1)/='A')return
    do i=1,6
       k(i)=ichar(s(i+1:i+1))-48
       if(k(i)<1.or.k(i)>choices(i))return
    enddo
    config=k
  end subroutine
  function encode_screen() result(s)
    character(7) s
    write(s,'(a,6i1)') 'A',config
  end function
  subroutine dimensions(preset,w,h)
    integer preset,w,h,i
    i=preset
    if(i==7) then
       i=5
       do while(i>1)
          if(res_w(i)<=desktop_w.and.res_h(i)<=desktop_h) exit
          i=i-1
       enddo
    endif
    if(i==6) then
       ! Largest safe 16:9 crop of the desktop for non-editor views.
       i=max(32,min(240,desktop_w/16,desktop_h/9))
       w=16*i; h=9*i
    else
       w=res_w(i); h=res_h(i)
    endif
  end subroutine
  subroutine surface(editing,ok)
    logical editing,ok
    integer w,h,j,stat,a,b,q
    integer,parameter :: scale(6)=[0,100,125,150,200,300]
    call dimensions(config(merge(4,3,editing)),w,h)
    a=512; b=288
    if(editing) then
       q=scale(config(5))
       if(q==0) q=max(100,min(400,100*(w/768)))
       a=max(512,w*100/q); b=max(288,h*100/q)
    endif
    if(.not.associated(pic))pic=>classic
    ok=.true.
    if(rw==w.and.rh==h.and.sw==a.and.sh==b) return
    pic=>classic
    if(allocated(desk_pixels)) deallocate(desk_pixels)
    if(allocated(expanded)) deallocate(expanded)
    if(allocated(map_x)) deallocate(map_x)
    stat=0
    if(a>512.or.b>288) allocate(desk_pixels(0:a-1,0:b-1),stat=stat)
    if(stat==0.and.(a/=w.or.b/=h)) allocate(expanded(0:w-1,0:h-1),map_x(0:w-1),stat=stat)
    if(stat/=0) then
       ok=.false.; w=512; h=288; a=w; b=h
       if(allocated(desk_pixels)) deallocate(desk_pixels)
       if(allocated(expanded)) deallocate(expanded)
       if(allocated(map_x)) deallocate(map_x)
    endif
    if(allocated(desk_pixels)) pic=>desk_pixels
    if(allocated(map_x)) then
       do j=0,w-1
          map_x(j)=((2*j+1)*a)/(2*w)
       enddo
    endif
    rw=w; rh=h; sw=a; sh=b
    extra_x=sw-512; extra_y=sh-288
    cw=384+extra_x; chh=168+extra_y
    trace_rows=min(16,4+extra_y/36)
  end subroutine
  subroutine magnify
    integer i,j,y,last
    if(.not.allocated(expanded))return
    last=-1
    do j=0,rh-1
       y=((2*j+1)*sh)/(2*rh)
       if(y==last) then
          expanded(:,j)=expanded(:,max(0,j-1))
       else
          do i=0,rw-1
             expanded(i,j)=pic(map_x(i),y)
          enddo
       endif
       last=y
    enddo
  end subroutine
end module
