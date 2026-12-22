! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Both layers use the editor's transaction ring. Only leads whose two
! ends were selected enter the clipboard. Live probes have no file state.
module patching
  use editor
  implicit none
  integer,parameter :: patch_menu=17,works_menu=18
  integer,parameter :: togglemode=1000,lab_menu=1001,works=1002,wire_tool=1003,spin=1004, &
       cycle_layer=1005,sim_hold=1006,sim_step=1007,sim_rate=1008,sim_back=1009,sim_reset=1010, &
       sim_edit=1011,clear_trace=1012,bend_key=1013,select_chip=1014,del_chip=1015,probe_key=1016
  character(11),parameter :: drawer(7)=[character(11)::'INPUTS','LOGIC','MEMORY','TIMING','MACHINERY','OUTPUTS','PAPER']
  integer,parameter :: palette_ids(12,7)=reshape([19,20,21,22,23,24,25,26,27,28,29,30,&
       1,2,3,4,5,6,7,8,44,0,0,0,9,10,11,18,0,0,0,0,0,0,0,0,12,13,14,15,16,17,0,0,0,0,0,0,&
       31,32,33,34,35,36,37,43,0,0,0,0,38,39,40,41,42,53,0,0,0,0,0,0,&
       45,46,47,48,49,50,51,52,0,0,0,0],[12,7])
  ! Signed terminal selector for precise, device-independent wiring at any zoom.
  integer :: exact_pin=0
  integer :: lab_origin=studio_home
  integer :: group_no=1,part_no=g_key,channel=1,bend=0,anchor=0,pin_no=1
  integer :: test_pin=0,terminal=5,trace_slot=1,latched=0
  integer :: lab_speed=3,lab_frame=0,works_origin=title
  integer,parameter :: divs(5)=[60,6,1,1,1],runs(5)=[1,1,1,2,4]
  logical :: diagnostic=.false.
  integer,parameter :: statistics=1017,stretch_x=1018,stretch_y=1019
  logical :: live=.false.,halt=.false.,single=.false.,analysing=.false.,official=.false.
  type(patch) :: clip
contains
  subroutine begin_panel
    diagnostic=.false.; live=.false.; halt=.false.; single=.false.; anchor=0; latched=0; test_pin=0
    probes=0; trace_slot=1; analysing=.false.; group_no=1; part_no=g_key; layer=2
    channel=1; bend=0; lab_speed=3
  end subroutine
  subroutine forget_probes
    probes=0; test_pin=0; trace_slot=1; anchor=0
  end subroutine
  subroutine switch_layer
    patching_mode=.not.patching_mode
    tool=0; drag=0; anchor=0; part_no=g_key
    call clamp_camera
    if(patching_mode) then
       layer=2
       call tell('PLACE A SWITCH AND LAMP. WIRE FROM GOLD TO BLUE.')
    endif
  end subroutine
  subroutine run_panel
    character(62) msg
    msg=fault(board)
    if(msg/='') then
       call tell(msg); return
    endif
    call install_layout(board)
    if(.not.memory_error)call begin_tape
    if(memory_error) then
       call tell('LOW MEMORY / SAVE BEFORE RUNNING'); return
    endif
    live=.true.; single=.false.; halt=.false.; patching_mode=.true.
    latched=0; lab_frame=0; toast_ticks=0; anchor=0; part_no=0
    if(rewind_slots<900) call tell('LARGE DELAYS / REWIND LIMITED TO '//num(rewind_slots)//' TICKS')
    if(test_pin==0.and.rack%n>0) then
       test_pin=1; terminal=merge(wiring_map%bank+1,1,outputs(rack%c(1))>0)
    endif
  end subroutine
  subroutine inspect_pin(i,j)
    integer i,j,u
    test_pin=i; terminal=j
    if(i==0.or..not.analysing) return
    u=2*wiring_map%bank*(i-1)+j
    if(any(probes(:trace_rows)==u)) return
    trace_slot=min(trace_slot,trace_rows)
    probe_trace(trace_slot,:)=-1
    probes(trace_slot)=u; trace_slot=mod(trace_slot,trace_rows)+1
  end subroutine
  ! Convert a pointer in a rotated cell to a numbered pin. Whole edge
  ! strips are active so a terminal never requires single-pixel precision.
  integer function pick_pin(p,output) result(j)
    type(chip) p
    logical output
    integer t,n,u,v
    u=mod(mx-canvas_x,zoom); v=mod(my-canvas_y,zoom)
    select case(p%rot)
    case(0)
       t=v
    case(1)
       t=zoom-1-u
    case(2)
       t=zoom-1-v
    case(3)
       t=u
    end select
    n=merge(outputs(p),inputs(p),output)
    j=max(1,min(n,1+t*n/zoom))
    if(exact_pin/=0)j=max(1,min(n,abs(exact_pin)))
  end function
  logical function output_side(p)
    type(chip) p
    integer u,v
    u=mod(mx-canvas_x,zoom)-zoom/2; v=mod(my-canvas_y,zoom)-zoom/2
    if(exact_pin/=0)then
       output_side=exact_pin>0;return
    endif
    output_side=inputs(p)==0
    if(inputs(p)*outputs(p)==0) return
    select case(p%rot)
    case(0)
       output_side=u>=0
    case(1)
       output_side=v>=0
    case(2)
       output_side=u<=0
    case(3)
       output_side=v<=0
    end select
  end function
  subroutine remove_lead(r,j)
    type(patch) r
    integer j
    r%l(j:r%m-1)=r%l(j+1:r%m); r%m=r%m-1
  end subroutine
  subroutine pull_chip(r,i)
    type(patch) r
    integer i,j
    do j=r%m,1,-1
       if(r%l(j)%src==r%c(i)%id.or.r%l(j)%dst==r%c(i)%id) call remove_lead(r,j)
    enddo
    r%c(i:r%n-1)=r%c(i+1:r%n); r%n=r%n-1
  end subroutine
  subroutine patch_edit(id)
    integer id,i,j,x,y,w,h,a,b,n,stat
    integer,allocatable :: idx(:)
    logical ok
    if(live) return
    associate(r=>board%wiring)
      if(id==24.or.id==25) then
         if(clip%n==0.and.id==24) return
      endif
      if(id/=24.and..not.any(chosen(:r%n))) return
      if(any(id==[22,23,25])) then
         clip=patch()
         if(.not.reserve(clip,r%n,r%m,.true.)) return
         do i=1,r%n
            if(.not.chosen(i)) cycle
            clip%n=clip%n+1; clip%c(clip%n)=r%c(i)
         enddo
         call sorted_ids(clip,idx,.false.,ok)
         if(.not.ok) then
            call tell('NOT ENOUGH SPACE FOR THE CLIPBOARD'); return
         endif
         ! Count first. Growing a consignment array for every tray
         ! makes duplication quadratic even with single-card readers.
         if(allocated(r%stock))then
            n=0
            do j=1,size(r%stock)
               if(index_id(clip,r%stock(j)%owner,idx)>0)n=n+1
            enddo
            if(n>0)then
               allocate(clip%stock(n),stat=stat)
               if(stat/=0)then
                  clip=patch()
                  call tell('NOT ENOUGH SPACE FOR THE CLIPBOARD');return
               endif
               n=0
               do j=1,size(r%stock)
                  if(index_id(clip,r%stock(j)%owner,idx)==0)cycle
                  n=n+1;clip%stock(n)=r%stock(j)
               enddo
            endif
         endif
         do j=1,r%m
            associate(wire=>r%l(j))
              if(index_id(clip,wire%src,idx)==0.or.index_id(clip,wire%dst,idx)==0) cycle
              clip%m=clip%m+1; clip%l(clip%m)=wire
            end associate
         enddo
         if(id==23) then
            call tell('COPIED '//num(clip%n)//' DEVICES AND '//num(clip%m)//' INTERNAL WIRES'); return
         endif
      endif
      call edit_begin
      if(id==24.or.id==25) then
         x=minval(clip%c(:clip%n)%x); y=minval(clip%c(:clip%n)%y)
         w=maxval(clip%c(:clip%n)%x)-x+1; h=maxval(clip%c(:clip%n)%y)-y+1
         if(id==24) then
            if(.not.insert_copy(gx-x,gy-y)) goto 90
         else
            if(.not.insert_copy(w,0)) then
               if(.not.insert_copy(0,h)) then
                  if(.not.insert_copy(0,-h)) goto 90
               endif
            endif
         endif
      else
         call sorted_ids(r,idx,.false.,ok)
         if(.not.ok) return
         n=0
         do j=1,r%m
            a=index_id(r,r%l(j)%src,idx); b=index_id(r,r%l(j)%dst,idx)
            if(chosen(a).or.chosen(b)) cycle
            n=n+1; r%l(n)=r%l(j)
         enddo
         r%m=n; n=0
         do i=1,r%n
            if(chosen(i)) cycle
            n=n+1; r%c(n)=r%c(i)
         enddo
         r%n=n
         chosen=.false.
      endif
      part_no=0; call forget_probes; call commit_edit(.true.)
      return
90    call restore(before); call tell('MAKE SPACE FOR THE COPIED CIRCUIT')
    end associate
  end subroutine
  logical function insert_copy(dx,dy)
    integer dx,dy,i,j,base,n,stat
    type(consignment),allocatable :: joined(:)
    integer,allocatable :: idx(:)
    logical ok
    insert_copy=.false.
    associate(r=>board%wiring)
      if(r%serial+clip%n>99999999) return
      if(stock_size(r)+stock_size(clip)>stock_budget)return
      if(.not.reserve(r,r%n+clip%n,r%m+clip%m)) return
      do i=1,clip%n
         associate(p=>clip%c(i))
           if(r%wide)then
              if(.not.within(p%x+dx,p%y+dy))return
              cycle
           endif
           if(p%x+dx<0.or.p%x+dx>=patch_width(r,board%width).or.p%y+dy<2.or.p%y+dy>r%rows+1) return
         end associate
      enddo
      call sorted_ids(clip,idx,.false.,ok)
      if(.not.ok) return
      chosen=.false.; base=r%n
      do i=1,clip%n
         r%n=r%n+1; r%c(r%n)=clip%c(i); chosen(r%n)=.true.
         associate(p=>r%c(r%n))
           p%id=r%serial; r%serial=r%serial+1; p%x=p%x+dx; p%y=p%y+dy
         end associate
      enddo
      if(.not.safe_patch(r,board%width)) then
         r%n=base; r%serial=r%serial-clip%n
         return
      endif
      if(allocated(clip%stock))then
         n=0
         if(allocated(r%stock))n=size(r%stock)
         allocate(joined(n+size(clip%stock)),stat=stat)
         if(stat/=0)then
            r%n=base;r%serial=r%serial-clip%n
            return
         endif
         do j=1,size(clip%stock)
            i=base+index_id(clip,clip%stock(j)%owner,idx)
            joined(n+j)=clip%stock(j)
            joined(n+j)%owner=r%c(i)%id
         enddo
         do j=1,n
            joined(j)%owner=r%stock(j)%owner;joined(j)%lane=r%stock(j)%lane
            call swap_bins(joined(j)%parcel,r%stock(j)%parcel)
         enddo
         call move_alloc(joined,r%stock)
      endif
      do j=1,clip%m
         associate(w=>clip%l(j))
           call connect(r,base+index_id(clip,w%src,idx),base+index_id(clip,w%dst,idx),w%ip,w%ch,w%op,w%bend)
         end associate
      enddo
      insert_copy=.true.
    end associate
  end function
  subroutine tune(field,step)
    integer field,step,i,d
    i=findloc(chosen,.true.,dim=1)
    if(i==0.or.i>board%wiring%n) return
    if(board%wiring%c(i)%k==g_voice.and.field/=1)return
    call edit_begin
    associate(p=>board%wiring%c(i))
      d=step
      if(p%k==g_tone) d=step*10
      select case(field)
      case(1)
         p%rot=modulo(p%rot+step,4)
      case(2)
         p%arg=max(minimum(p%k),min(maximum(p%k),p%arg+d))
         if(p%k==g_clock) p%duty=min(p%duty,p%arg-1)
         p%initial=min(p%initial,initial_limit(p))
      case(3)
         p%duty=max(1,min(p%arg-1,p%duty+step))
      case(4)
         p%initial=modulo(p%initial+step,initial_limit(p)+1)
      end select
    end associate
    if(.not.safe_patch(board%wiring,board%width)) then
       call restore(before); call tell('DISCONNECT THE LAST PIN BEFORE REDUCING WIDTH'); return
    endif
    call forget_probes
    call commit_edit(.true.)
  end subroutine
  subroutine join_cells(i)
    integer i,j,q
    if(anchor==0.or.i==0) return
    associate(r=>board%wiring)
      if(inputs(r%c(i))==0) then
         call tell('CONNECT TO A BLUE INPUT'); return
      endif
      q=pick_pin(r%c(i),.false.)
      do j=1,r%m
         associate(w=>r%l(j))
           if(w%src/=r%c(anchor)%id.or.w%dst/=r%c(i)%id.or.w%op/=pin_no.or.w%ip/=q) cycle
           if(w%ch==5)cycle
           w%ch=channel; w%bend=bend
           return
         end associate
      enddo
      if(.not.reserve(r,r%n,r%m+1)) then
         call tell('WIRE BUDGET REACHED / SAVE BEFORE RESIZING'); return
      endif
      call connect(r,anchor,i,q,channel,pin_no,bend)
    end associate
  end subroutine
  subroutine patch_press(button,shift)
    integer button,i,j,k
    logical shift,out
    if(drag/=0) return
    associate(r=>board%wiring)
      i=at_device(gx,gy)
      if(button==2) then
         drag=5; pan_from=panx; pan_top=pany; ax=mx; ay=my; return
      endif
      if(i>0) then
         out=output_side(r%c(i))
         k=pick_pin(r%c(i),out)+merge(wiring_map%bank,0,out)
         call inspect_pin(i,k)
      endif
      if(live) then
         if(i>0.and.button==1) then
            if(r%c(i)%k==g_key) manual(i)=1-manual(i)
            if(r%c(i)%k==g_button) then
               latched=i; manual(i)=1
            endif
         endif
         return
      endif
      ax=gx; ay=gy; call edit_begin
      if(button==3.or.part_no==-2) then
         anchor=0
         if(i==0) return
         if(part_no==-1) then
            do j=r%m,1,-1
               associate(w=>r%l(j))
                 if((w%src==r%c(i)%id.and.w%op+wiring_map%bank==k).or.(w%dst==r%c(i)%id.and.w%ip==k)) then
                    call remove_lead(r,j); call commit_edit(.true.); return
                 endif
               end associate
            enddo
            call tell('RIGHT CLICK A CONNECTED PIN TO UNPLUG')
         else
            call pull_chip(r,i); chosen=.false.; call forget_probes; call commit_edit(.true.)
         endif
         return
      endif
      if(part_no==-1.and..not.shift) then
         if(i==0) then
            anchor=0; return
         endif
         if(anchor>0) then
            call join_cells(i); anchor=0; call commit_edit(.true.); return
         endif
         if(outputs(r%c(i))==0) then
            call tell('START FROM A GOLD OUTPUT'); return
         endif
         anchor=i; pin_no=pick_pin(r%c(i),.true.); drag=6
         return
      endif
      if(i/=0.or.shift.or.part_no==0) then
         if(i==0) then
            if(.not.shift) chosen=.false.
            drag=7
         else
            if(.not.shift.and..not.chosen(i)) chosen=.false.
            chosen(i)=.not.shift.or..not.chosen(i)
            drag=8
         endif
         before%picked=chosen(:r%n); return
      endif
      if(.not.reserve(r,r%n+1,r%m).or.r%serial>=99999999) then
         call tell('RACK FULL / REMOVE A PART FIRST'); return
      endif
      call put_chip(r,part_no,gx,gy)
      chosen=.false.; chosen(r%n)=.true.
      test_pin=r%n; terminal=merge(wiring_map%bank+1,1,outputs(r%c(r%n))>0)
      call commit_edit(.true.)
    end associate
  end subroutine
  subroutine patch_move(dx,dy)
    integer dx,dy,i
    associate(r=>board%wiring)
      if(drag==7) then
         chosen(:r%n)=before%picked
         do i=1,r%n
            associate(p=>r%c(i))
              if(p%x>=min(ax,gx).and.p%x<=max(ax,gx).and.p%y>=min(ay,gy).and.p%y<=max(ay,gy)) chosen(i)=.true.
            end associate
         enddo
      else
         call restore(before)
         do i=1,r%n
            if(.not.chosen(i)) cycle
            r%c(i)%x=r%c(i)%x+dx; r%c(i)%y=r%c(i)%y+dy
         enddo
         bad_drop=.not.safe_patch(r,board%width)
         if(bad_drop) call restore(before)
      endif
    end associate
  end subroutine
  subroutine patch_end
    integer i
    if(drag==6) then
       i=at_device(gx,gy)
       if(pointing.and.i>0) then
          if(i/=anchor.or..not.output_side(board%wiring%c(i))) then
             call join_cells(i); anchor=0; call commit_edit(.true.)
          endif
       else
          anchor=0
       endif
    else if(drag==8.and..not.bad_drop.and.(gx/=ax.or.gy/=ay)) then
       call commit_edit(.true.)
    endif
    drag=0; bad_drop=.false.
  end subroutine
end module
