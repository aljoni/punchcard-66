! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  logical function access_tray(a)
    integer a,i
    access_tray=a>freight%base
    if(access_tray.or.a<1)return
    i=(a+2)/3
    access_tray=transport(rack%c(i)%k).and..not.btest(rack%c(i)%initial,0).and.within_reach(rack%c(i))
    if(rack%c(i)%k>=g_bin.and.mod(a-1,3)/=0)access_tray=.false.
  end function
  logical function allow_hand(e,creative)
    type(handling) e
    logical creative
    integer i,j,k,u
    allow_hand=.false.
    if(.not.allocated(freight%bin))return
    if(min(e%a,e%b)<1.or.max(e%a,e%b)>freight%base+max_pockets)return
    if(min(e%row,e%col,e%value)<0.or.max(e%row,e%col,e%value)>max_roll)return
    if(.not.creative)then
       if(.not.access_tray(e%a).or..not.access_tray(e%b))return
    endif
    if(.not.make_pocket(max(e%a,e%b)))return
    select case(e%op)
    case(op_take)
       if(e%b<=freight%base)then
          i=(e%b+2)/3
          if(.not.compatible(rack%c(i)%k,freight%bin(e%a),1+mod(e%b-1,3)))return
       endif
    case(op_home:op_fire)
       if(e%a>freight%base)return
       i=(e%a+2)/3
       if(.not.transport(rack%c(i)%k))return
    case default
       if(creative)then
          allow_hand=.true.;return
       endif
       if(e%a<=freight%base)return
       if(e%op/=op_stock.and.e%b<=freight%base)return
       if(e%op==op_stock)then
          if(e%b>freight%base)return
          i=(e%b+2)/3;k=rack%c(i)%k
          if(.not.btest(rack%c(i)%initial,1))return
          if(k==g_stock.and.e%value==card_form.and.e%col==1)then
             allow_hand=.true.
          else if(k==g_coil.and.e%value==reels.and.e%col==rack%c(i)%arg)then
             allow_hand=.true.
          endif
          return
       endif
       if(e%op==op_hole.or.e%op==op_loop.or.&
          ((e%op==op_join.or.e%op==op_split).and.freight%bin(e%a)%form/=card_form))then
          do j=1,size(wiring_map%stations)
             i=wiring_map%stations(j)
             if(.not.access_tray(3*i-2))cycle
             k=rack%c(i)%k
             if(k==g_press.or.(k<=g_tpunch.and.btest(rack%c(i)%initial,1)))then
                allow_hand=.true.;return
             endif
          enddo
          return
       endif
    end select
    allow_hand=.true.
  end function
  logical function handle_media(e,creative)
    type(handling) e
    logical creative,ok
    integer i,j,t
    handle_media=.false.;clack=0
    if(.not.allow_hand(e,creative))then
       paper_message='OUT OF REACH / USE A KEYPUNCH OR UNLOCKED MACHINE';return
    endif
    paper_message='CHECK STOCK, ROOM AND MEDIA TYPE'
    if(e%op>=op_home.and.e%op<=op_fire)then
       i=(e%a+2)/3
       call head_action(i,e%op,sample_pins(i),ok)
    else
       ok=stock_edit(e,creative)
       clack=merge(13,16,e%op==op_hole)
    endif
    if(.not.ok)return
    if(e%op==op_take)then
       do j=1,2
          t=merge(e%a,e%b,j==1)
          if(t>freight%base.or.mod(t,3)/=2)cycle
          i=(t+2)/3
          call mvbits(0_8,0,20,bits(i),32)
          bits(i)=ibclr(ibclr(bits(i),29),30)
       enddo
    endif
    do j=1,size(wiring_map%stations)
       call reader_signals(wiring_map%stations(j))
    enddo
    call drive
    handle_media=.true.;paper_message=''
  end function
  ! Mask 3 is reserved in older files. One transaction takes a recorded
  ! time step but does not advance gravity, transport or the gate clock.
  logical function manual_frame(e,recording)
    type(handling) e
    logical recording
    manual_frame=.false.
    if(dead/=0.or.won/=0.or..not.allocated(freight%bin))return
    if(.not.allow_hand(e,.false.))then
       paper_message='STAND AT AN UNLOCKED MACHINE OR A KEYPUNCH';return
    endif
    call record_frame
    if(.not.handle_media(e,.false.))then
       call back(1);return
    endif
    elapsed=elapsed+1
    if(recording.and.elapsed<=max_ticks)then
       captured(elapsed:elapsed)='3'
       hand_count=hand_count+1;hand_log(hand_count)=e
    endif
    manual_frame=.true.
  end function
  logical function route_step(key,s,events,which,legacy)
    logical,optional :: legacy
    character key
    integer s,which,m
    type(handling),allocatable :: events(:)
    route_step=.false.;s=0
    m=index(alphabet,key)-1
    if(m==3)then
       if(.not.allocated(events))return
       if(which>=size(events))return
       which=which+1
       route_step=manual_frame(events(which),.false.)
       s=clack
    else
       if(m<0.or.(mod(m,4)==3.and.m/=15))return
       if(present(legacy))old_landing=legacy
       call advance(m,s)
       old_landing=.false.
       route_step=.true.
    endif
  end function
