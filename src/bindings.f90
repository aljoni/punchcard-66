! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Each column describes one action in a context. Slots 1/2 are SDL
! scancodes or mouse buttons, 3/4 are logical gamepad contacts.
module bindings
  use iso_c_binding
  implicit none
  integer,parameter :: ctx_play=1,ctx_nav=2,ctx_edit=3,ctx_bench=4,ctx_punch=5,ctx_film=6,ctx_screen=7, &
       action_count=104, first_act(8)=[1,14,28,50,67,81,89,105], knob_count=20
  character(16),parameter :: group_label(7)=[character(16)::'PLAY','NAVIGATION','DESIGNER','LIVE BENCH',&
       'KEYPUNCH','PLAYBACK','DISPLAY LAB']
  character(16),parameter :: act_name(action_count)=[character(16):: &
       'LEFT','RIGHT','JUMP','SWAP','PAPER','REWIND',&
       'PAUSE','LAYER','SOLUTION','RESET','END TEST','SOUND',&
       'INTERACT','LEFT','RIGHT','UP','DOWN','ACCEPT',&
       'BACK','PREVIOUS','NEXT','OPTIONS','EXTRA','MORE',&
       'GUIDE','PREVIOUS FOCUS','NEXT FOCUS','LEFT','RIGHT','UP',&
       'DOWN','PLACE','CANCEL','TOOLS','PAPER','PREV TOOL',&
       'NEXT TOOL','COMMANDS','PLAY TEST','MULTI SELECT','ERASE','ADDRESS MAP',&
       'PINS','ROTATE','WIRE','ZOOM IN','ZOOM OUT','LAYER',&
       'SWITCH MODE','LEFT','RIGHT','UP','DOWN','OPERATE',&
       'END RUN','PANEL','PAPER','ANALYSER','OVERLAY','COMMANDS',&
       'PAUSE','REWIND','STEP','ADDRESS MAP','PINS','RESET',&
       'LEFT','RIGHT','UP','DOWN','PUNCH','BAG',&
       'PANEL','CLOSE','PAGE BACK','PAGE AHEAD','FIRST','LAST',&
       'ZOOM','CORRECT','SLOWER','FASTER','PAUSE','LEAVE',&
       'INPUTS','RESTART','STEP','LAYER','LESS','MORE',&
       'UP','DOWN','APPLY','CANCEL','CHART','COMPARE',&
       'PREV PAGE','NEXT PAGE','PROFILE','LINK','SPLIT','SPLIT LEFT',&
       'SPLIT RIGHT','DEFAULTS']
  integer,parameter :: defaults(4,action_count)=reshape([ &
       80,4,14,27,79,7,15,28,44,26,1,0,8,27,2,36,5,0,4,0,29,0,35,0,&
       41,0,7,0,15,0,10,0,11,0,11,0,21,0,9,0,62,0,5,0,16,0,8,0,&
       0,0,3,0,80,4,14,27,79,7,15,28,82,26,12,29,81,22,13,30,40,44,1,0,&
       41,0,2,0,75,0,10,0,78,0,11,0,59,0,7,0,0,0,3,0,0,0,4,0,&
       0,0,5,0,0,0,35,0,0,0,36,0,80,4,14,27,79,7,15,28,82,0,12,29,&
       81,22,13,30,40,44,1,0,41,0,2,0,0,0,3,0,5,0,4,0,47,0,10,0,&
       48,0,11,0,0,0,5,0,62,0,7,0,225,0,35,0,0,0,36,0,66,0,8,0,&
       0,0,9,0,21,0,0,0,26,0,0,0,46,0,0,0,45,0,0,0,15,0,0,0,&
       19,0,0,0,80,0,14,27,79,0,15,28,82,0,12,29,81,0,13,30,0,0,1,0,&
       41,62,2,0,0,0,3,0,5,0,4,0,12,0,10,0,15,0,11,0,0,0,5,0,&
       19,0,7,0,29,0,35,0,55,0,36,0,66,0,8,0,0,0,9,0,21,0,0,0,&
       80,0,14,27,79,0,15,28,82,0,12,29,81,0,13,30,44,0,1,0,41,0,2,0,&
       0,0,3,0,5,0,4,0,75,0,10,0,78,0,11,0,74,0,35,0,77,0,36,0,&
       29,0,7,0,42,0,9,0,80,4,14,27,79,7,15,28,44,0,1,7,41,11,2,0,&
       12,0,3,0,21,0,4,0,55,0,11,36,15,0,10,0,80,0,14,27,79,0,15,28,&
       82,0,12,29,81,0,13,30,40,0,1,7,41,0,2,0,19,0,3,0,6,0,4,0,&
       75,0,10,0,78,0,11,0,43,0,5,0,15,0,8,0,22,0,9,0,47,0,35,0,&
       48,0,36,0,21,0,0,0],[4,action_count])
  integer :: binding(4,action_count)=defaults
  character(18),parameter :: dial_label(knob_count)=[character(18):: &
       'LEFT DEAD ZONE','RIGHT DEAD ZONE','STICK PRESS','STICK RELEASE',&
       'TRIGGER PRESS','TRIGGER RELEASE','CURSOR SPEED','ACCELERATION',&
       'INVERT X','INVERT Y','SWAP STICKS','REPEAT DELAY',&
       'REPEAT INTERVAL','TOGGLE REWIND','LARGER FOCUS','VIBRATION',&
       'STRENGTH','PROMPTS','LEFT HANDED','HOLD TO PAINT']
  integer,parameter :: standard(*)=[18,20,48,32,35,20,5,4,0,0,0,20,5,0,1,1,45,0,0,1],&
       dial_minimum(*)=[5,5,15,5,10,3,1,0,0,0,0,6,1,0,0,0,0,0,0,0],&
       dial_maximum(*)=[50,50,95,90,98,95,12,9,1,1,1,60,20,1,1,1,100,3,1,1]
  integer :: tuning(knob_count)=standard, face_label(4)=0
  logical :: panel_mode=.false.
  logical :: pad_recent=.false.,input_requested=.false.
  character(8),parameter :: contacts(0:36)=[character(8)::'NONE','SOUTH','EAST','WEST','NORTH','VIEW','GUIDE',&
       'MENU','LS','RS','LB','RB','UP','DOWN','LEFT','RIGHT','MISC','R1 AUX','L1 AUX','R2 AUX','L2 AUX',&
       'TOUCH','EXTRA 2','EXTRA 3','EXTRA 4','EXTRA 5','EXTRA 6','LS LEFT','LS RIGHT','LS UP','LS DOWN',&
       'RS LEFT','RS RIGHT','RS UP','RS DOWN','LT','RT']
  character(8),parameter :: face_names(8)=[character(8)::'A','B','X','Y','CROSS','CIRCLE','SQUARE','TRIANGLE']
  interface
     type(c_ptr) function scan_name(k) bind(c,name='SDL_GetScancodeName')
       import
       integer(c_int),value::k
     end function
  end interface
contains
  logical function pad_hints()
    pad_hints=tuning(18)>=2.or.(tuning(18)==0.and.pad_recent)
  end function
  function ascii_label(ptr) result(s)
    type(c_ptr) ptr
    character(60) s
    character(c_char),pointer :: chars(:)
    integer i,k
    s=''
    if(.not.c_associated(ptr))return
    call c_f_pointer(ptr,chars,[len(s)])
    do i=1,len(s)
       k=ichar(chars(i));if(k==0)exit
       if(k<32.or.k>126)k=45
       s(i:i)=char(k-merge(32,0,k>=97.and.k<=122))
    enddo
  end function
  function key_name(k,pad) result(t)
    integer k,j
    logical pad
    character(14) t
    t='NONE'
    if(k<=0)return
    if(pad)then
       j=k
       if(tuning(19)==1.and.(k==10.or.k==11))j=21-k
       if(tuning(19)==1.and.k>=35)j=71-k
       t=contacts(j)
       if(j<=4.and.tuning(18)/=2)then
          if(face_label(j)>0.and.face_label(j)<=8)t=face_names(face_label(j))
       endif
    else if(k>511)then
       write(t,'("MOUSE ",i0)')k-511
    else
       t=ascii_label(scan_name(k))
       if(t=='')write(t,'("KEY ",i0)')k
    endif
  end function
  function cue(g,i) result(t)
    integer g,i,j,k
    character(:),allocatable :: t
    j=first_act(g)+i-1;k=merge(3,1,pad_hints())
    if(binding(k,j)==0)k=k+1
    t=trim(key_name(binding(k,j),pad_hints()))
  end function
  function cap(g,i,n) result(t)
    integer g,i,n
    character(:),allocatable :: t
    t=cue(g,i)
    if(len(t)>n)t=t(:n)
  end function
  logical function adapted(g)
    integer g,a,b
    a=first_act(g);b=first_act(g+1)-1
    adapted=pad_hints().or.any(binding(:2,a:b)/=defaults(:2,a:b))
  end function
  integer function find_action(g,k,pad) result(i)
    integer g,k,j,l
    logical pad
    l=merge(3,1,pad)
    do j=first_act(g),first_act(g+1)-1
       if(any(binding(l:l+1,j)==k))then
          i=j-first_act(g)+1;return
       endif
    enddo
    i=0
  end function
  logical function valid_dials(v)
    integer v(knob_count)
    valid_dials=all(v>=dial_minimum.and.v<=dial_maximum).and.v(3)>v(4).and.v(5)>v(6)
  end function
  function encode_input() result(s)
    character(6+3*knob_count+12*action_count) s
    write(s,'("OPR001",*(i3.3))')tuning,binding
  end function
  logical function decode_input(s) result(ok)
    character(*) s
    integer v(knob_count),b(4,action_count),i,j,k,g,l
    ok=.false.
    if(len(s)/=len(encode_input()))return
    if(s(:6)/='OPR001'.or.verify(s(7:),'0123456789')/=0)return
    read(s(7:),'(*(i3))',iostat=i)v,b
    if(i/=0)return
    if(.not.valid_dials(v).or.any(b(1:2,:)>516).or.any(b(3:4,:)>36))return
    if(any(b(:2,:)==61).or.any(b(:2,:)==69))return
    do g=1,7
       do j=first_act(g),first_act(g+1)-1
          do l=1,3,2
             do i=l,l+1
                k=b(i,j);if(k==0)cycle
                if(count(b(l:l+1,first_act(g):first_act(g+1)-1)==k)/=1)return
             enddo
          enddo
       enddo
    enddo
    binding=b;tuning=v;ok=.true.
  end function
end module
