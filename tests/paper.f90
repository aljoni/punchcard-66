! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program paper_tests
  use display
  use controller
  implicit none
  type(bundle) a,b
  type(volume),save :: v,u
  character(:),allocatable :: data,s
  character(80) err
  integer i,j,k,t,n,checks,d,ev
  logical ok
  character(255) arg
  writing=.false.;root='';checks=0
  call get_command_argument(1,arg)
  if(arg=='--receive')then
     call get_command_argument(2,arg)
     call unpack(load_text(trim(arg),max_file),u,.false.,err)
     call verify(err==''.and.u%n==8,'foreign paper deck')
     if(command_argument_count()>=3)then
        call get_command_argument(3,arg)
        call verify(unwrap(load_text(trim(arg),max_file),b),'foreign packet')
        call verify(wrapping(b)==wrapping(u%bays(4)%plan%wiring%stock(1)%parcel),'packet matches stack')
     endif
     print *,'PASS foreign paper programmes and recordings'
     stop
  endif
  a=blank_pack(card_form,1)
  do j=1,12
     do i=1,80
        call verify(holes(a,1,i)==2**(j-1)-1,'raw bits')
        call imprint(a,1,i,ibset(holes(a,1,i),j-1))
        call verify(holes(a,1,i)==2**j-1,'bit order')
     enddo
  enddo
  a=blank_pack(card_form,2048)
  do i=1,a%n
     call imprint(a,i,80,i)
  enddo
  s=wrapping(a)
  call verify(unwrap(s,b),'stock packet')
  call verify(b%raw==a%raw,'card image')
  do i=1,2048
     call verify(shift_one(a,b,.false.),'FIFO')
     call verify(holes(b,b%n,80)==i,'FIFO order')
  enddo
  do i=1,2048
     call verify(shift_one(b,a,.true.),'reverse transfer')
  enddo
  call verify(serial_stock(a)==serial_stock(b),'order restored')
  a=blank_pack(reels,max_roll)
  do i=1,256
     call imprint(a,1,i,i-1)
     call verify(holes(a,1,i)==i-1,'tape data')
  enddo
  call imprint(a,1,max_roll,129)
  s=wrapping(a)
  call verify(unwrap(s,b),'long reel')
  call verify(b%raw==a%raw,'exact reel')
  call verify(.not.unwrap(s(:len(s)-1),b),'truncated reel')
  s(60:60)='X'
  call verify(.not.unwrap(s,b),'corrupt reel')
  call verify(.not.read_stock('1'//repeat('0',52),b),'bad card length')
  call verify(.not.read_stock('4'//repeat('0',52),b),'bad type')
  call verify(.not.read_stock('2'//repeat('0',52),b),'control codes')
  associate(r=>v%bays(1)%plan%wiring)
    r%bench=.true.;r%wide=.true.
    call put_chip(r,g_reader,-1000000,6,2)
    call put_chip(r,g_punch,1000000,6,2)
    do i=1,12
       call connect(r,1,2,6+i,1,i)
    enddo
    do j=1,2
       a=blank_pack(card_form,2)
       if(j==1)then
          do i=1,80
             call imprint(a,1,i,mod(i*809,4096))
          enddo
          call imprint(a,2,80,4095)
       endif
       call seed_stock(r,j,1,a)
    enddo
    call verify(safe_patch(r,32),'media patch')
    call install_layout(v%bays(1)%plan);call begin_tape
    do i=1,324
       call advance(1,ev)
    enddo
    call verify(freight%bin(6)%n==2,'two copies')
    do j=1,2
       do i=1,80
          call verify(holes(freight%bin(6),j,i)==holes(r%stock(1)%parcel,j,i),'parallel copy')
       enddo
    enddo
    call back(324)
    call verify(freight%bin(3)%n+freight%bin(6)%n==0,'undo ejection')
    call verify(serial_stock(freight%bin(4))==r%stock(2)%parcel%raw,'undo all punches')
    call verify(serial_stock(freight%bin(1))==r%stock(1)%parcel%raw,'undo read')
    data=packed(v,'BAY')
    call unpack(data,u,.false.,err)
    if(err/='')print *,err
    call verify(err=='','read format four')
    call verify(packed(u,'BAY')==data,'lossless programme')
    data(9:11)='3 3'
    call unpack(data,u,.false.,err)
    call verify(err/='','legacy format refuses new machinery')
  end associate
  v=volume();v%n=8;v%collection=.true.
  do i=1,10
     call print_sample(u%bays(1)%plan,i)
     call verify(safe_patch(u%bays(1)%plan%wiring,32),'example wiring')
  enddo
  do i=1,8
     associate(p=>v%bays(i))
       call press_bay(p%plan,i)
       if(fault(p%plan)/='')print *,i,fault(p%plan)
       call press_demo(p,i)
       call verify(check_route(p%plan,p%computer),'press demo '//num(i))
       call verify(p%computer%prize==1,'optional tube '//num(i))
       print '(a24,i5,a,i2,a)',print_names(i),elapsed,' ticks ',hand_count,' transactions'
     end associate
  enddo
  data=packed(v,'DECK')
  call unpack(data,u,.false.,err)
  if(err/='')print *,err
  call verify(err=='','paper campaign round trip')
  call verify(packed(u,'DECK')==data,'preserve solution events')
  if(arg=='--send')then
     call get_command_argument(2,arg)
     open(75,file=trim(arg),access='stream',form='unformatted',status='replace')
     write(75)data
     close(75)
     if(command_argument_count()>=3)then
        call get_command_argument(3,arg)
        open(75,file=trim(arg),access='stream',form='unformatted',status='replace')
        write(75)wrapping(v%bays(4)%plan%wiring%stock(1)%parcel)
        close(75)
     endif
  endif
  call verify_operations
  call check_desk
  print '(a,i0)','PASS paper checks ',checks
contains
  subroutine verify_operations
    integer h,z,q,c,j,d,m
    integer(8),allocatable :: old(:)
    type(bundle) w
    type(layout) plan
    character(:),allocatable :: text
    ! Gameplay transactions use ordinary reach, stock and write restrictions.
    call press_bay(plan,2)
    call install_layout(plan);call begin_tape
    h=freight%base+1
    call verify(.not.manual_frame(handling(op_take,h,5),.false.),'cannot load distant head')
    call verify(.not.manual_frame(handling(op_stock,h+1,h+1,1,1,1),.false.),'no forged supply')
    do j=1,12
       call verify(manual_frame(handling(op_hole,h,h,1,80,2**(j-1)),.false.),'permanent punch')
       call verify(holes(freight%bin(h),1,80)==2**j-1,'punch accumulates')
    enddo
    call verify(manual_frame(handling(op_hole,h,h,1,80,255),.false.),'punch again')
    call verify(.not.manual_frame(handling(op_remove,h,h,1,80,1),.false.),'cannot undo with head')
    call verify(holes(freight%bin(h),1,80)==4095,'punch is OR')
    call back(13)
    call verify(holes(freight%bin(h),1,80)==0,'undo punches')
    call press_bay(plan,4)
    call install_layout(plan);call begin_tape
    h=freight%base+1
    text=serial_stock(freight%bin(h))
    call verify(manual_frame(handling(op_name,h,h,1,1,0,'NORTH'),.false.),'card name')
    call verify(manual_frame(handling(op_note,h,h,1,1,0,'SORT FIRST'),.false.),'note')
    call verify(manual_frame(handling(op_title,h,h,1,1,0,'BAG'),.false.),'stack title')
    call verify(manual_frame(handling(op_shift,h,h,2,1),.false.),'pick and insert')
    call verify(holes(freight%bin(h),1,1)==1,'order changed')
    call verify(manual_frame(handling(op_split,h,h+1,0,1),.false.),'divide stack')
    call verify(manual_frame(handling(op_join,h,h+1,0,0),.false.),'prepend')
    call verify(manual_frame(handling(op_split,h,h+1,0,2,1),.false.),'pull card')
    call verify(manual_frame(handling(op_discard,h,h),.false.),'dispose')
    call back(8)
    call verify(serial_stock(freight%bin(h))==text.and.freight%bin(h+1)%n==0,'restore ordered labels')
    call press_bay(plan,7)
    call install_layout(plan);call begin_tape
    h=freight%base+1;text=serial_stock(freight%bin(h))
    call verify(manual_frame(handling(op_split,h,h+1,1,3),.false.),'cut after sprocket')
    call verify(manual_frame(handling(op_join,h,h+1,1,3),.false.),'splice tape')
    call verify(text==serial_stock(freight%bin(h)),'rejoin parity')
    call verify(manual_frame(handling(op_loop,h,h),.false.),'splice loop')
    call verify(.not.manual_frame(handling(op_split,h,h+1,1,4),.false.),'open loop first')
    call back(3)
    call verify(freight%bin(h)%form==reels.and.text==serial_stock(freight%bin(h)),'cut reversal')
    ! Checkpoint captures media. A later death restores it along with unit and circuit.
    plan%wiring%wide=.true.
    call add_part(plan,component(0,flag_part,3,14))
    call install_layout(plan);call begin_tape
    call verify(manual_frame(handling(op_loop,h,h),.false.),'loop before checkpoint')
    do j=1,20
       call advance(2,d)
       if(station%id>0)exit
    enddo
    call verify(station%id>0,'entered checkpoint')
    call verify(manual_frame(handling(op_discard,h,h),.false.),'discard beyond checkpoint')
    dead=1
    do j=1,27
       call advance(1,d)
    enddo
    call verify(freight%bin(h)%form==loops.and.text==serial_stock(freight%bin(h)),'restore loop after death')
    call begin_tape
    call verify(freight%bin(h)%form==reels,'restart restores paper')
    ! Simultaneous senders. A reel may never displace an existing reel.
    plan=layout()
    associate(r=>plan%wiring)
      r%bench=.true.;r%wide=.true.
      call put_chip(r,g_tread,-1000000,4,2)
      call put_chip(r,g_tread,1000000,4,2)
      call put_chip(r,g_bin,3,5)
      call connect(r,1,3,1,5,1)
      call connect(r,2,3,1,5,1)
      do j=1,2
         w=blank_pack(reels,1);call imprint(w,1,1,j)
         call seed_stock(r,j,2,w)
      enddo
      call verify(safe_patch(r,32),'two simultaneous senders')
      call install_layout(plan);call begin_tape
      old=bits
      call advance(1,d);call advance(1,d)
      call verify(holes(freight%bin(7),1,1)==1.and.btest(bits(2),29),'first wins and second blocked')
      call verify(holes(freight%bin(5),1,1)==2,'no lost stock')
      call record_frame
      call verify(handle_media(handling(op_take,7,10),.true.),'empty full tray')
      call advance(1,d);call advance(1,d)
      call verify(holes(freight%bin(7),1,1)==2.and..not.btest(bits(2),29),'retry blocked reel')
      call back(5)
      call verify(all(bits==old).and.freight%bin(7)%n==0.and.freight%bin(10)%n==0,'all device state restored')
      call verify(holes(freight%bin(2),1,1)==1.and.holes(freight%bin(5),1,1)==2,'rewind physical ownership')
      r%c(1)%arg=3600
      call install_layout(plan);call begin_tape
      do j=1,2048
         call advance(1,d)
      enddo
      old=bits
      call verify(btest(old(1),63),'phase reaches high bit')
      call advance(1,d);call back(1)
      call verify(all(bits==old),'full word restoration')
      r%l(1)%op=3
      call verify(.not.safe_patch(r,32),'invalid diversion')
      r%l(1)%op=1;r%c(3)%k=g_punch
      call verify(.not.safe_patch(r,32),'wrong kind of chute')
    end associate
    plan=layout()
    associate(r=>plan%wiring)
      r%bench=.true.
      call put_chip(r,g_stock,2,6,2,initial=2)
      call put_chip(r,g_punch,9,6)
      call connect(r,1,2,1,5)
      call put_chip(r,g_high,4,3)
      call connect(r,3,2,1);call connect(r,3,2,6);call connect(r,3,2,18)
      call seed_stock(r,2,2,blank_pack(card_form,1))
      call install_layout(plan);call begin_tape
      ! Simulate a full inverse journal without allocating 32 MiB.
      journal%bytes=journal_limit
      call advance(1,d)
      call verify(position_of(bits(2))==1.and.holes(freight%bin(5),1,1)==0,'failed fire holds simultaneous step')
      call verify(btest(bits(2),29).and.btest(bits(2),30),'failed fire raises block and error')
      call back(1)
      journal%bytes=0
      do j=1,9
         call advance(1,d)
      enddo
      call verify(holes(freight%bin(5),1,1)==2048.and.position_of(bits(2))==2,'fire before step, edge once')
      call verify(freight%bin(4)%n==1.and.btest(bits(1),29),'dispenser back pressure')
      call back(9)
      call verify(freight%bin(4)%n==0.and.freight%used==160,'undo stock creation')
      r%l(2)=r%l(4);r%m=2
      r%c(2)%arg=2;r%c(2)%initial=4*79
      call install_layout(plan);call begin_tape
      journal%bytes=journal_limit
      call advance(1,d);call advance(1,d)
      call verify(btest(bits(2),29).and.position_of(bits(2))==80,'auto punch holds last column when full')
      call verify(freight%bin(6)%n==0.and.holes(freight%bin(5),1,80)==0,'no unfinished sheet delivered')
      journal%bytes=0
      call advance(1,d);call advance(1,d)
      call verify(freight%bin(6)%n==1.and.holes(freight%bin(6),1,80)==2048,'retry punches before eject')
      call back(2)
      call verify(position_of(bits(2))==80.and.btest(bits(2),29).and.freight%bin(6)%n==0,'undo retry')
      call verify(holes(freight%bin(5),1,80)==0,'undo last punch')
    end associate
    do j=1,10
       call print_sample(plan,j)
       call install_layout(plan);call begin_tape
       do z=1,2000
          call advance(1,d)
       enddo
       select case(j)
       case(1:3)
          call verify(sum(freight%bin%n)==1,'recirculation')
       case(4,6)
          call verify(freight%bin(6)%n==4,'copy count')
          do q=1,4
             do c=1,80
                k=holes(freight%bin(3),q,c)
                if(j==6)k=4095-k
                call verify(k==holes(freight%bin(6),q,c),'independent reference copy')
             enddo
          enddo
       case(5)
          call verify(freight%bin(4)%n==2.and.freight%bin(7)%n==2,'sorting')
          do m=1,2
             call verify(.not.btest(holes(freight%bin(4),m,80),0).and.btest(holes(freight%bin(7),m,80),0),'classification')
          enddo
       case(7,9)
          call verify(position_of(bits(1))==7,'powered tape loops')
       case(8)
          call verify(freight%bin(6)%n==64.and.any([(holes(freight%bin(6),1,q)>0,q=1,64)]),'signal log')
       case(10)
          call verify(freight%bin(9)%n==80,'mixed medium')
          do q=1,80
             call verify(holes(freight%bin(9),1,q)==iand(ieor(q*3,2**mod(q-1,8)),255),'mixer')
          enddo
       end select
    enddo
  end subroutine
  subroutine check_desk
    integer j,i,x,y
    type(bundle) f
    type(monitor_card) eye
    character(:),allocatable :: bytes
    logical good
    call surface(.false.,good)
    call show_screen(title)
    hit(5)=.true.;call step_game
    call verify(view==works_menu.and.paper_series,'menu')
    do i=1,8
       call action(1300+i)
       call verify(view==running.and.official,'paper campaign')
       call solution
       do j=1,len(sheet%computer%keys)
          call step_game
          if(mod(j,23)==0)call paint
       enddo
       call verify(won/=0.and.tube/=0,'watch all transactions')
       call leave_film
       call verify(elapsed==0.and.won==0,'return from film')
       call exit_custom
    enddo
    call action(1302);hit(5)=.true.;call step_game
    call verify(paper_open,'open paper')
    call paint;call point_mouse(56,212,1,1,1)
    call paint
    call point_mouse(58,75,1,1,1)
    call point_mouse(58,93,0,0,0)
    call point_mouse(58,93,1,-1,1)
    call verify(holes(freight%bin(target_bin),1,1)==5,'mouse punch')
    call verify(ticks==0.and.elapsed==2,'stationary transactions')
    call point_mouse(58,75,3,1,1);call point_mouse(58,75,3,-1,1)
    call verify(holes(freight%bin(target_bin),1,1)==5,'no erase in play')
    call close_stock
    call solution
    do j=1,167
       call step_game
    enddo
    call leave_film
    call verify(holes(freight%bin(freight%base+1),1,1)==5.and.hand_count==2,'film restores bag')
    call back(1)
    call verify(holes(freight%bin(freight%base+1),1,1)==1,'film restores undo')
    call restart_custom
    call verify(hand_count==0.and.freight%bin(freight%base+1)%n==1,'restart custom bag')
    call exit_custom
    call action(1911);call paint;call open_stock;call paper_action(3)
    call verify(paper_page==2,'first card')
    bytes=wrapping(freight%bin(target_bin))
    do i=1,custom_slot
       eye%slot=i
       eye%own=cards(:,9);eye%own(22)=7
       call cut_video;call fx_prepare(eye,915,515,.false.,good)
       call verify(good,'desk profile')
       do j=2,4
          call paper_action(j);call paint
          call fx_process(16666667_8*j)
          call verify(paper_page==j-1.and.wrapping(freight%bin(target_bin))==bytes,'desk view preserves holes')
          if(i/=1)call verify(maxval(fx_pixels)>0,'visible desk')
       enddo
       call fx_release
    enddo
    eye%slot=1;call fx_prepare(eye,1024,576,.false.,good);call paper_action(3)
    call paint;call point_mouse(58,75,3,1,1);call point_mouse(58,75,3,-1,1)
    call verify(holes(board%wiring%stock(1)%parcel,1,1)==2048,'creative erase')
    call paper_action(53)
    call verify(holes(board%wiring%stock(1)%parcel,1,1)==2049,'undo correction')
    call paper_action(54)
    call verify(holes(board%wiring%stock(1)%parcel,1,1)==2048,'redo correction')
    call paper_action(3)
    i=level_undo
    call point_mouse(58,75,1,1,1);call point_mouse(63,75,0,0,0);call point_mouse(63,75,1,-1,1)
    call verify(level_undo==i+1.and.btest(holes(board%wiring%stock(1)%parcel,1,2),0),'single brush transaction')
    call paper_action(53)
    call verify(paper_page==2.and.hole_col==2,'undo retains view')
    hole_col=1;call paper_action(28)
    call verify(target_bin>freight%base,'copy in pocket')
    call paper_action(41);call paper_input('COPY');call submit_paper
    call paper_action(49)
    call verify(holes(freight%bin(2),1,1)==2048.and.holes(freight%bin(target_bin),1,1)==2049,'independent copies')
    call paper_action(36)
    call verify(extension=='.p66paper'.and.unwrap(transfer_data,f),'desk export')
    dialog=0;call place_packet(f)
    call verify(freight%used==480,'desk import')
    call close_stock;call paint
    chosen=.false.;chosen(1)=.true.
    call patch_edit(25)
    call verify(size(board%wiring%stock)==4,'copy reader stock')
    call undo(-1);call verify(size(board%wiring%stock)==3,'undo reader copy')
    call undo(1);call verify(size(board%wiring%stock)==4,'redo reader copy')
    call patch_edit(26)
    call verify(size(board%wiring%stock)==3,'prune orphan')
    call action(1914);call paint;call open_stock;call paper_action(4)
    call paper_action(301);call paper_action(6);call paper_action(101)
    call verify(wiring_map%chute(1,1)==4,'connect chute')
    call paper_action(5);call paper_action(50)
    call verify(wiring_map%chute(1,1)==0,'cut chute')
    call close_stock
    call action(1201);call action(1157)
    do i=1,2
       call action(1350+i);gx=5+9*i;gy=7
       call patch_press(1,.false.);call patch_end;call paint
    enddo
    call verify(board%wiring%n==2,'place reader and punch')
    do j=1,12
       test_pin=1;call open_stock;call paper_action(4)
       call paper_action(200+j)
       test_pin=2;call open_stock;call paper_action(4)
       call paper_action(106+j);call close_stock
    enddo
    call verify(board%wiring%m==12.and.safe_layout(board),'labelled full bus')
    call open_stock;call paper_action(10);call paper_action(30)
    call paper_input('5');call submit_paper
    call verify(freight%bin(4)%n==5,'hopper stock')
    call close_stock
    bytes=packed(job,'LOCAL')
    call unpack(bytes,u,.true.,err);call verify(err=='','reopen stocked panel')
    call action(1917);call paint;call run_panel
    do i=1,5
       config(4:5)=[i,1];call surface(.true.,good);call paint
       call open_stock;call paper_action(3);call paint
       call verify(paper_open.and.paper_page==2,'scaled stock view')
       x=(sw-512)/2;y=(sh-288)/2
       call point_mouse(x+58,y+75,1,1,1);call point_mouse(x+58,y+75,1,-1,1)
       call verify(hole_col==1.and.hole_row==1,'scale mapping')
       call close_stock
       do j=1,24
          call run_logic
       enddo
       call verify(position_of(bits(1))==1+2*i,'tape playback unaffected by resolution')
    enddo
    config=default_screen;call surface(.false.,good)
    call action(sim_edit)
    call blank_job;call begin_panel;call setup_board
    patching_mode=.true.
    associate(w=>board%wiring)
       w%bench=.true.;w%wide=.true.
       call put_chip(w,g_reader,4,5,12,initial=4*7+1,rot=2);call put_chip(w,g_punch,7,5,12)
       call put_chip(w,g_reader,-20,5)
       call connect(w,1,2,1,5,2)
       f=blank_pack(card_form,1)
       do i=1,3
          call imprint(f,1,80,101*i)
          call seed_stock(w,1,i,f)
       enddo
       call seed_stock(w,3,2,f);call seed_stock(w,0,28,f)
       f=blank_pack(card_form,3)
       do i=1,3
          call imprint(f,i,1,10*i)
       enddo
       f%title='IN ORDER'
       call seed_stock(w,2,1,f)
       chosen=.false.;chosen(:2)=.true.
       call patch_edit(25)
       call verify(w%n==5.and.w%m==2.and.size(w%stock)==10,'multi-tray duplication excludes pockets and other chips')
       call verify(w%l(2)%ch==5.and.w%l(2)%src==4.and.w%l(2)%dst==5,'duplicate internal chute')
       do i=1,3
          call verify(w%stock(6+i)%owner==4.and.w%stock(6+i)%lane==i,'tray owner')
          call verify(holes(w%stock(6+i)%parcel,1,80)==101*i,'tray bits')
       enddo
       call verify(w%c(4)%arg==12.and.w%c(4)%initial==29.and.w%c(4)%rot==2,'copy drive, position, lock and rotation')
       call verify(w%stock(10)%parcel%title==f%title.and.serial_stock(w%stock(10)%parcel)==f%raw,'ordered hopper')
       call verify(w%stock(5)%owner==0.and.w%stock(5)%lane==28.and.count(w%stock%owner==0)==1,'bag isolation')
       call imprint(w%stock(7)%parcel,1,80,0)
       call verify(holes(w%stock(1)%parcel,1,80)==101,'tray copies independent')
       call undo(-1);call verify(w%n==3.and.w%m==1.and.size(w%stock)==6,'undo multi-tray')
       call undo(1);call verify(w%n==5.and.w%m==2.and.size(w%stock)==10,'redo multi-tray')
       call verify(serial_stock(w%stock(10)%parcel)==f%raw.and.w%stock(10)%owner==w%c(5)%id,'redo queue and owner')
       call verify(w%l(2)%src==w%c(4)%id.and.w%l(2)%dst==w%c(5)%id.and.w%l(2)%ch==5,'redo internal chute')
    end associate
  end subroutine
  subroutine verify(truth,why)
    logical truth
    character(*) why
    if(.not.truth)then
       print *,checks,why
       error stop 'paper regression'
    endif
    checks=checks+1
  end subroutine
end program
