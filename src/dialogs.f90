! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module desktop_input
  use iso_c_binding
  use operator_station,only: operator_pointer,typing_pad,edit_letters,typed_exchange,show_commands,panel_page
  use studio_controls
  implicit none
  private
  public :: exercise_pointer,mouse_event,receive_text,receive_drop,dialog_tick,dialog_event,file_event
  integer,parameter :: file_event=int(z'8066')
  logical :: waiting=.false.,text_on=.false.
  interface
     logical(c_bool) function info_box(flags,title,text,window) bind(c,name='SDL_ShowSimpleMessageBox')
       import
       integer(c_int),value :: flags
       character(c_char) :: title(*),text(*)
       type(c_ptr),value :: window
     end function
     logical(c_bool) function project(r,x,y,wx,wy) bind(c,name='SDL_RenderCoordinatesToWindow')
       import
       type(c_ptr),value :: r
       real(c_float),value :: x,y
       real(c_float) wx,wy
     end function
     logical(c_bool) function convert(r,wx,wy,x,y) bind(c,name='SDL_RenderCoordinatesFromWindow')
       import
       type(c_ptr),value :: r
       real(c_float),value :: wx,wy
       real(c_float) x,y
     end function
     logical(c_bool) function post(e) bind(c,name='SDL_PushEvent')
       import
       type(c_ptr),value :: e
     end function
     function duplicate_string(s) result(p) bind(c,name='SDL_strdup')
       import
       type(c_ptr),value :: s
       type(c_ptr) p
     end function
     subroutine release(p) bind(c,name='SDL_free')
       import
       type(c_ptr),value :: p
     end subroutine
     integer(c_size_t) function length_of(s) bind(c,name='strlen')
       import
       type(c_ptr),value :: s
     end function
     logical(c_bool) function enable(w) bind(c,name='SDL_StartTextInput')
       import
       type(c_ptr),value :: w
     end function
     logical(c_bool) function disable(w) bind(c,name='SDL_StopTextInput')
       import
       type(c_ptr),value :: w
     end function
     subroutine choose(cb,arg,w,f,n,path,multi) bind(c,name='SDL_ShowOpenFileDialog')
       import
       type(c_funptr),value :: cb
       type(c_ptr),value :: arg,w,f,path
       integer(c_int),value :: n
       logical(c_bool),value :: multi
     end subroutine
     subroutine save_as(cb,arg,w,f,n,path) bind(c,name='SDL_ShowSaveFileDialog')
       import
       type(c_funptr),value :: cb
       type(c_ptr),value :: arg,w,f,path
       integer(c_int),value :: n
     end subroutine
  end interface
contains
  function string_of(p) result(s)
    type(c_ptr) p
    character(:),allocatable :: s
    character(c_char),pointer :: buf(:)
    integer n,i
    s=''
    if(.not.c_associated(p)) return
    n=int(length_of(p))
    if(n<1.or.n>32767) return
    call c_f_pointer(p,buf,[n])
    s=repeat(' ',n)
    do i=1,n
       s(i:i)=buf(i)
    enddo
  end function
  subroutine exercise_pointer(renderer,x,y)
    type(c_ptr) renderer
    integer x,y
    integer(c_int32_t) raw(32)
    integer(c_int64_t),target :: event(16)
    real(c_float) wx,wy,a,b,u,v
    integer i
    a=x+.5;b=y+.5
    ! Invert the lens for the test injector only. Physical pointer events
    ! always use the forward sampling transform in mouse_event.
    if(fx_active)then
       do i=1,10
          u=a;v=b;call fx_pointer(u,v)
          a=a+(x+.5-u);b=b+(y+.5-v)
       enddo
    endif
    if(.not.project(renderer,a*rw/sw,b*rh/sh,wx,wy)) error stop 'window projection'
    raw=0; raw(1)=1025; raw(7)=65793
    raw(8)=transfer(wx,0); raw(9)=transfer(wy,0)
    event=transfer(raw,event)
    call mouse_event(renderer,event)
    raw(1)=1026; raw(7)=65537
    event=transfer(raw,event)
    call mouse_event(renderer,event)
    if(abs(mx-x)>1.or.abs(my-y)>1) error stop 'logical pointer transform'
  end subroutine
  subroutine mouse_event(renderer,event)
    type(c_ptr) renderer
    integer(c_int64_t),target :: event(16)
    integer(c_int32_t) words(32)
    real(c_float) xy(32)
    integer d
    real(c_float) x,y
    words=transfer(event,words); xy=transfer(event,xy)
    if(words(1)/=1027) then
       if(.not.convert(renderer,xy(8),xy(9),x,y)) return
       x=x*sw/rw; y=y*sh/rh
       if(fx_active)call fx_pointer(x,y)
    endif
    select case(words(1))
    case(1024)
       call operator_pointer(floor(x),floor(y),0,0,0,event(2))
    case(1025,1026)
       call operator_pointer(floor(x),floor(y),ibits(words(7),0,8),merge(1,-1,words(1)==1025),ibits(words(7),16,8),event(2))
    case(1027)
       if(typing_pad.or.show_commands.or.panel_page>0)return
       d=nint(xy(8))
       if(words(9)==1) d=-d
       call wheel(max(-3,min(3,d)))
    end select
  end subroutine
  subroutine receive_text(addr)
    integer(c_int64_t) addr
    type(c_ptr) p
    p=transfer(addr,p)
    if(typing_pad)then
       call edit_letters(string_of(p))
    else if(panel_page>0)then
       return
    else if(paper_field/=0)then
       call paper_input(string_of(p))
    else if(map_typing)then
       call map_text(string_of(p),.false.)
    else
       call input_text(string_of(p),.false.)
    endif
  end subroutine
  subroutine receive_drop(addr)
    integer(c_int64_t) addr
    type(c_ptr) p
    if(dialog==0.and.question==0.and..not.paper_open.and..not.live.and.drag==0.and..not.recovery.and.&
         any(view==[title,workbench,music_hall,studio_home]))then
       p=transfer(addr,p)
       if(is_midi(string_of(p)))then
          import_source=view;call midi_file(string_of(p));return
       endif
    endif
    if((view/=title.and.view/=library.and.view/=studio_home).or.dialog/=0.or.recovery.or.question/=0) then
       call tell('DROP A FILE AT THE TITLE OR CUSTOM DECKS'); return
    endif
    p=transfer(addr,p); dialog=1
    if(view/=library) from_list=view
    call choose_path(string_of(p))
  end subroutine
  ! SDL may invoke this on a worker thread. Pass only an owned copy back
  ! to the main loop. No editor state or Fortran I/O on the callback.
  recursive subroutine picked(user,list,which_filter) bind(c)
    type(c_ptr),value :: user,list
    integer(c_int),value :: which_filter
    type(c_ptr),pointer :: paths(:)
    type(c_ptr) copy
    integer(c_int64_t),target :: event(16)
    event=0; event(1)=file_event; copy=c_null_ptr
    if(c_associated(list)) then
       call c_f_pointer(list,paths,[1])
       if(c_associated(paths(1))) copy=duplicate_string(paths(1))
    else
       event(3)=1
    endif
    event(4)=transfer(copy,event(4))
    if(.not.post(c_loc(event)).and.c_associated(copy)) call release(copy)
  end subroutine
  subroutine dialog_event(event)
    integer(c_int64_t) event(16)
    type(c_ptr) p
    p=transfer(event(4),p)
    waiting=.false.
    if(c_associated(p)) then
       if(dialog==1.and.view/=library) from_list=view
       if(dialog==3)then
          call midi_file(string_of(p))
       else if(paper_open)then
          call paper_file(string_of(p))
       else
          call choose_path(string_of(p))
       endif
       call release(p)
    else
       if(event(3)/=0) call tell('FILE PICKER UNAVAILABLE / CHECK DESKTOP PORTAL')
       dialog=0
    endif
  end subroutine
  subroutine dialog_tick(window)
    type(c_ptr) window
    logical(c_bool) ok
    character(32,kind=c_char),save,target :: filename
    if(details_message/='') then
       ok=info_box(64,'Punchcard 66  /  Card details'//c_null_char,trim(details_message)//c_null_char,window)
       if(.not.ok) call tell('CANNOT OPEN SYSTEM TEXT VIEW')
       details_message=''; held=.false.; hit=.false.
    endif
    if((typing.or.map_typing.or.paper_field/=0.or.typing_pad).neqv.text_on) then
       if(typing.or.map_typing.or.paper_field/=0.or.typing_pad) then
          ok=enable(window)
       else
          ok=disable(window)
       endif
       text_on=typing.or.map_typing.or.paper_field/=0.or.typing_pad
    endif
    if(dialog==0.or.waiting.or.typed_exchange) return
    waiting=.true.; held=.false.; hit=.false.
    if(dialog==1.or.dialog==3) then
       call choose(c_funloc(picked),c_null_ptr,window,c_null_ptr,0,c_null_ptr,.false._c_bool)
    else
       filename='Punchcard'//trim(extension)//c_null_char
       call save_as(c_funloc(picked),c_null_ptr,window,c_null_ptr,0,c_loc(filename))
    endif
  end subroutine
end module
