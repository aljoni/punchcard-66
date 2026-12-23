! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Run from an empty test directory. Never discover a real profile.
program acceptance
  use operator_station
  use sdl3
  implicit none
  type,bind(c)::virtual_desc
     integer(c_int) :: version=0
     integer(c_int16_t) :: fields(12)=[1,0,0,0,6,15,0,0,0,0,0,0]
     integer(c_int) :: buttons=32767,axes=63
     type(c_ptr) :: ptr(13)=c_null_ptr
  end type
  interface
    integer(c_int) function pad_AttachVirtualJoystick(v0) bind(c,name="SDL_AttachVirtualJoystick")
      import
      type(c_ptr),value :: v0
    end function
    type(c_ptr) function pad_OpenJoystick(v0) bind(c,name="SDL_OpenJoystick")
      import
      integer(c_int),value :: v0
    end function
    logical(c_bool) function pad_DetachVirtualJoystick(v0) bind(c,name="SDL_DetachVirtualJoystick")
      import
      integer(c_int),value :: v0
    end function
     subroutine pad_CloseJoystick(v0) bind(c,name="SDL_CloseJoystick")
      import
      type(c_ptr),value :: v0
    end subroutine
    logical(c_bool) function pad_SetJoystickVirtualButton(v0,v1,v2) bind(c,name="SDL_SetJoystickVirtualButton")
      import
      type(c_ptr),value :: v0
      integer(c_int),value :: v1
      logical(c_bool),value :: v2
    end function
    logical(c_bool) function pad_SetJoystickVirtualAxis(v0,v1,v2) bind(c,name="SDL_SetJoystickVirtualAxis")
      import
      type(c_ptr),value :: v0
      integer(c_int),value :: v1
      integer(c_int16_t),value :: v2
    end function
     subroutine pad_PumpEvents() bind(c,name="SDL_PumpEvents")
      import

    end subroutine
     subroutine pad_UpdateJoysticks() bind(c,name="SDL_UpdateJoysticks")
      import

    end subroutine
  end interface
  type(virtual_desc),target::desc
  character(48),target::model='PC-66 / VIRTUAL OPERATOR'//c_null_char
  type(c_ptr) joy,second
  integer identity,guest,cases,serial,video,t,j,k,frame_no,u,previous_mask
  integer(2) audition_pcm(2,block_n)
  integer(8) ns,start_ns
  character(80) opt
  logical proof,pad_only
  logical(c_bool) ok
  character(:),allocatable:: saved_input
  cases=0;ns=0;serial=0;frame_no=0;previous_mask=0
  call get_command_argument(1,opt);proof=opt=='--capture'
  ! The default suite adds device-switching tests. Keep the filmed route
  ! and its headless equivalent free of keyboard and pointer injections.
  pad_only=proof.or.opt=='--pad-only'
  if(proof)open(newunit=video,file='route.bgr0',access='stream',form='unformatted',status='replace')
  if(exists('synthetic'))error stop 'use a fresh working directory'
  call at_root(files,'synthetic')
  if(.not.make_dir(files%data))error stop 'test directory'
  call studio_start;call loadrm(1)
  if(opt=='--hall'.or.opt=='--mixing')then
     if(.not.make_dir(root))error stop
     if(.not.make_dir(join(root,'exchange')))error stop
     if(.not.store_text(join(root,'exchange/SCORE.MID'),&
          load_text('../../music/canon/canon_per_3_violini_e_basso.mid',midi_bytes),.false.))error stop
  endif
  ok=SDL_Init(8192);if(.not.ok)error stop 'SDL init'
  call station_start(.true.)
  call tick
  call check_config
  call meter_seat('no pad')
  desc%version=c_sizeof(desc);desc%ptr(1)=c_loc(model)
  call plug_in(identity,joy);call tick;call tick
  call expect(current_pad>0,'connected')
  call expect(units(current_pad)%instance==identity,'selected virtual pad')
  call expect(.not.units(current_pad)%rumble,'unsupported rumble')
  call meter_seat('idle pad')
  if(opt=='--mixing')then
     call tap(11);call pick_id(2003)
     call pick_id(2037);call expect(reader_fx,'mechanical reader sound')
     call pick_id(2037);call expect(.not.reader_fx,'quiet reader sound')
     call pick_id(2001);call pick_id(2027);call type_chars('SCORE.MID');call tap(7)
     call expect(view==smf_view,'MIDI keyboard')
     call pick_id(2204);call expect(end_tick==0,'mute whole selection')
     call pick_id(2203);call pick_id(2237)
     call expect(.not.draft_midi%desk(4)%enabled,'exclude one')
     call pick_id(2201);call pick_id(2225);call pick_id(2209)
     call expect(draft_midi%desk(4)%offset==1,'pitch')
     call pick_id(2202);call pick_id(2112);call pick_id(2112)
     call expect(import_choices%timing==clock_auto,'automatic default')
     call pick_id(2121);call expect(import_choices%timing==clock_economy,'stock economy')
     call pick_id(2122);call expect(import_choices%timing==clock_precision,'precision timing')
     call pick_id(2123);call pick_id(2108);call expect(import_choices%period==4,'manual timing')
     call pick_id(2124);call expect(clock_details,'inspect stock and wiring')
     call pick_id(2120);call expect(import_choices%timing==clock_auto.and..not.clock_details,'back to auto')
     call pick_id(2210);call expect(rolling,'start')
     call pick_id(2215);call pick_id(2214);call pick_id(2216);call pick_id(2217)
     call expect(punch_loop.and.mark_out>mark_in,'loop')
     call pick_id(2205);call pick_id(2229);call pick_id(2246)
     call pick_id(2250);call pick_id(2252);call pick_id(2255);call pick_id(2264)
     call expect(btest(draft_midi%desk(1)%sound%initial,solo_bit),'solo')
     call expect(btest(draft_midi%desk(2)%sound%initial,mute_bit),'mute')
     call tap(2);call expect(.not.mix_visible,'return to press')
     call pick_id(2116)
     call expect(view==workbench.and.board%wiring%n==10,'filtered board')
     call expect(master_step(board%wiring%c(3))==30,'master recall')
     ok=pad_DetachVirtualJoystick(identity);call pad_CloseJoystick(joy)
     call station_end;call SDL_Quit
     print '(a,i0,a,i0,a)','PASS console pad / ',cases,' checks / ',frame_no,' frames'
     stop
  endif
  if(opt=='--hall')then
     call tap(11);call expect(view==music_hall,'visit music hall')
     call pick_id(2033);call pick_id(2031);call expect(visitor==1,'walk')
     call pick_id(2003);call pick_id(2020);call expect(levels(1)==62,'music volume')
     call pick_id(2002);call pick_id(2007);call expect(house_choice==2,'canon')
     call pick_id(2008);call expect(assignments(1)==2,'assign')
     call pick_id(2010);call pick_id(apply);call expect(assignments(1)==1,'restore')
     call pick_id(2027);call expect(typing_pad.and.typed_exchange,'MIDI path')
     call type_chars('SCORE.MID');call tap(7)
     call expect(view==smf_view.and.report_midi%n==1956,'read whole piece')
     call pick_id(2105);call pick_id(2117);call expect(view==studio_mix,'voice settings')
     call pick_id(2041);call pick_id(2072);call tap(2)
     call expect(view==smf_view.and.knob(draft_midi%desk(2)%sound,1)==6,'override')
     call pick_id(2116);call expect(view==workbench.and.board%wiring%n==13,'build from pad')
     call tap(7);call expect(live,'run from pad')
     ok=pad_DetachVirtualJoystick(identity);call pad_CloseJoystick(joy)
     call station_end;call SDL_Quit
     print '(a,i0,a,i0,a)','PASS Music Hall pad / ',cases,' checks / ',frame_no,' frames'
     stop
  endif
  call axis(1,3000);call tick
  call expect(.not.pad_recent,'drift')
  call axis(1,0);call tick
  call tap(13);call tap(12);call photo('title')
  call tap(7);call expect(settings_open,'settings')
  call tap(3);call expect(panel_page==1,'input')
  call tap(15);call expect(tuning(1)==standard(1)+1,'calibrate')
  call photo('response')
  call tap(3);call expect(all(tuning==standard),'default')
  call tap(11);call photo('bindings')
  call tap(1);call tap(1);call expect(clash/=0,'binding conflict')
  call tap(2);call expect(all(binding==defaults),'cancel edit')
  call tap(1);call tap(3);call tap(1)
  call expect(binding(3,1)==3,'assign button')
  call tap(8);call expect(binding(3,1)==14,'row restore')
  if(.not.pad_only)then
     call tap(14);call tap(14);call tap(1)
     call physical_key(20,.true.,.false.,ns);call physical_key(20,.false.,.false.,ns)
     call expect(binding(1,1)==20.and.binding(3,1)==14,'independent keyboard capture')
     call tap(1);call operator_pointer(10,10,4,1,1,ns)
     call expect(binding(1,1)==515,'mouse capture')
     call tap(7);call tap(7)
     call expect(all(binding==defaults),'restore all')
  endif
  call tap(11)
  call axis(1,14530);call axis(4,-22500);call buttons([3,15]);call tick
  call photo('diagnostics')
  call buttons([0]);call axis(1,0);call axis(4,0);call tick
  call tap(1);call tap(2);call expect(panel_page==0,'close input')
  call expect(pad_hints(),'pad hints')
  if(.not.pad_only)then
     call operator_pointer(5,5,0,0,0,ns)
     call expect(.not.pad_hints(),'mouse prompts')
     call tap(12);call operator_pointer(6,6,0,0,0,ns)
     call expect(pad_hints(),'mouse jitter')
  endif
  saved_input=load_text(join(files%config,'operator.cfg'),4096)
  call expect(saved_input==encode_input(),'persist')
  call tap(4);call expect(lab_open,'display lab')
  call tap(15);call tap(11);call tap(3);call tap(9);call trigger(6)
  call photo('display')
  call tap(5);call tap(8);call tap(4);call tap(4)
  call tap(8);call tap(5);call tap(5);call tap(5)
  call tap(1);call expect(.not.settings_open.and.screens%area(1)%slot/=1,'apply display')
  call buttons([1]);call tick;call tick;call expect(view==running,'start')
  call expect(.not.held(space),'accept release gate')
  call buttons([0]);call tick;call photo('game')
  call tap(2);call trigger(5);call expect(rewinding>0,'rewind input')
  call tap(9);call expect(reset_start<0.and.elapsed>0,'tap reset cancelled')
  call buttons([9]);do j=1,48
     call tick
  enddo
  call expect(elapsed<4,'hold reset')
  do j=1,48
     call tick
  enddo
  call expect(elapsed>=48,'no repeated reset')
  call buttons([0]);call tick
  call tap(11);call expect(replay>0,'watch solution')
  call tap(2);call expect(replay==0,'stop playback')
  call tap(7);call tap(13)
  call expect(view==paused.and.cursor==2,'restart option')
  call buttons([1]);call tick
  do j=offset(1),offset(2)-1
     k=mod(records(j),16)
     call buttons([merge(14,0,mod(k,4)==0),merge(15,0,mod(k,4)==2),merge(1,0,btest(k,2)),merge(2,0,btest(k,3))])
     do t=1,records(j)/16
        call tick
     enddo
  enddo
  call buttons([0]);call tick
  call expect(view==cleared.and.bottles(1)==1,'complete bay one and tube')
  call tap(2);call expect(view==title,'leave')
  call tap(4);call expect(view==works_menu.and.paper_series,'paper')
  call pick_id(1301);call tap(4);call photo('inventory')
  call pick_id(13);call expect(freight%bin(freight%base+1)%n==1,'collect card')
  call tap(4);call delivery
  call tap(2)
  call expect(view==works_menu,'return to paper menu')
  call pick_id(1302);call tap(4);call tap(3)
  call expect(context_id()==ctx_punch,'open punch')
  call tap(1);call tap(13);call tap(13);call tap(1);call photo('punch')
  call tap(7);call expect(hole_zoom==2,'punch zoom')
  call tap(10);call tap(11);call expect(hole_col==41,'punch paging')
  call expect(holes(freight%bin(target_bin),1,1)==5,'manual holes')
  call trigger(6);call expect(hole_col==80,'last')
  call trigger(5);call expect(hole_col==1,'first')
  call tap(4);call delivery
  call tap(2);call tap(2)
  call expect(view==title,'back to title')
  do j=1,3
     call tap(13)
  enddo
  call tap(1);call pick_id(new_bay);call pick_id(200)
  call expect(view==workbench,'designer')
  call tap(12);call tap(12);call tap(12);call tap(12);call tap(12);call photo('designer')
  call axis(3,22000);call tick;call axis(3,0);call tick
  call expect(cursor_pad,'fine cursor')
  call command(meta);call pick_id(601);call expect(typing_pad,'typewriter')
  call trigger(5);call trigger(5)
  call type_chars('SHIFT 6');call photo('typing');call tap(7)
  call pick_id(apply);call expect(board%info%name=='SHIFT 6','title')
  call tap(1);call command(togglemode)
  call tap(8);call pick_id(goto_key)
  call type_chars('1000,5');call tap(7)
  call expect(gx==1000.and.gy==5,'address entry')
  call expect(patching_mode,'logic layer')
  call choose_part(1154,1113);call tap(1);call command(spin)
  call expect(board%wiring%n==1,'machinery')
  call command(earlier);call command(later)
  call expect(board%wiring%n==1,'redo')
  call tap(8);call pick_id(mark_key);call type_chars('BASE');call tap(7)
  call expect(note_count(board)>0,'bookmark')
  if(atlas_open)call tap(2)
  call command(keep);call command(go_back)
  call pick_id(lab_menu);call pick_id(1201)
  call move_right(8)
  do j=1,6
     call tap(12)
  enddo
  call choose_part(1154,1113);call tap(1);call move_right(3)
  call choose_part(1157,1351);call tap(1);call move_right(3)
  call choose_part(1156,1138);call tap(1)
  call expect(board%wiring%n==3,'clock reader and lamp')
  call command(closer);call command(closer)
  call expect(zoom>12,'zoom')
  do j=1,6
     call tap(14)
  enddo
  call tap(9);call tap(1);call move_right(3);call tap(1)
  call expect(board%wiring%m==1,'clock to reader')
  call tap(9)
  do j=1,11
     call tap(11);call expect(active_pin==j+1,'next terminal')
  enddo
  call photo('wiring');call tap(1);call move_right(3);call tap(1)
  call photo('connected')
  call expect(board%wiring%m==2.and.board%wiring%l(2)%op==12,'reader output twelve')
  call tap(14);call tap(14);call tap(14);call tap(4);call pick_id(30)
  call tap(1);call tap(7);call expect(paper_page==2,'new stock')
  call tap(1);call tap(2);call pick_id(11);call pick_id(14)
  call expect(freight%bin(5)%n==1,'stock reader')
  call tap(4);call tap(7);call expect(live,'run')
  call tap(7);call expect(halt,'pause')
  call command(probe_key);call tap(9);call tap(1);call trigger(6)
  call expect(analysing.and.any(probes>0),'trace')
  call tap(7)
  do j=1,55
     call tick
  enddo
  call tap(7);call photo('trace')
  if(.not.pad_only.or.proof)call scale_check
  call trigger(5);call expect(halt,'simulation rewind')
  call tap(2)
  call command(send);call type_chars('CLOCK');call tap(7)
  call expect(exists(join(join(root,'exchange'),'CLOCK.p66bay')),'controller export')
  call command(keep);call expect(.not.dirty,'save machine')
  call command(go_back);call pick_id(open_list);call tap(11);call tap(4)
  call expect(view==workbench.and.board%wiring%m==2,'reopen')
  call command(go_back);call pick_id(bring)
  call expect(typing_pad.and.typed_exchange,'exchange panel')
  call type_chars('CLOCK.');call tap(5);call type_chars('P66BAY');call tap(7)
  call expect(view==library.and.load_ok.and.matches==3,'import controller copy')
  call tap(2)
  if(view==studio_home)call tap(2)
  call expect(view==title,'home')
  call exercise_devices
  call buttons([5,7])
  do j=1,74
     call tick
  enddo
  call expect(all(screens%area%slot==1),'safe classic')
  call photo('recovery')
  do j=1,140
     call tick
  enddo
  call expect(panel_page==1,'recovery panel')
  call buttons([0]);call tick;call tap(2)
  call tap(2);call tap(1);call expect(quit,'shut down')
  ok=pad_DetachVirtualJoystick(identity);call pad_CloseJoystick(joy)
  call station_end;call SDL_Quit
  if(proof)close(video)
  print '(a,i0,a,i0,a)','PASS operator / ',cases,' checks / ',frame_no,' frames'
contains
  subroutine plug_in(id,h)
    integer id
    type(c_ptr) h
    id=pad_AttachVirtualJoystick(c_loc(desc));if(id==0)error stop 'attach'
    h=pad_OpenJoystick(id)
    if(.not.c_associated(h))error stop 'open'
    ok=pad_SetJoystickVirtualAxis(h,4,-32767_c_int16_t)
    ok=pad_SetJoystickVirtualAxis(h,5,-32767_c_int16_t)
  end subroutine
  subroutine tick
    integer(c_int64_t),target::e(16)
    integer w(32)
    call pad_UpdateJoysticks
    do while(SDL_PollEvent(c_loc(e)))
       w=transfer(e,w)
       select case(w(1))
       case(1541,1542,1619:1621,1617)
          call pad_event(w(1),w(5),iand(w(6),255))
       end select
    enddo
    ns=ns+16666667;call station_tick(ns);call paint_station
    if(opt=='--mixing')call music_tick(audition_pcm,0)
    frame_no=frame_no+1
    if(proof.and.mod(frame_no,2)==0)write(video)pic
  end subroutine
  subroutine expect(test,msg)
    logical test
    character(*) msg
    cases=cases+1
    if(test)return
    print *,msg,frame_no,view,focus,nports,paper_page,context_id(),panel_page,cursor,group_no,part_no
    print *,trim(toast),' / ',trim(paper_message),' / ',trim(station_note)
    call photo('error')
    error stop 'operator acceptance'
  end subroutine
  subroutine buttons(ids)
    integer ids(:),b
    do b=1,15
       ok=pad_SetJoystickVirtualButton(joy,b-1,logical(any(ids==b),c_bool))
       if(.not.ok)error stop 'virtual button'
    enddo
  end subroutine
  subroutine axis(i,value)
    integer i,value
    ok=pad_SetJoystickVirtualAxis(joy,i-1,int(value,c_int16_t))
    if(.not.ok)error stop 'virtual axis'
  end subroutine
  subroutine tap(b)
    integer b
    call buttons([b]);call tick
    call buttons([0]);call tick
  end subroutine
  subroutine trigger(i)
    integer i
    call axis(i,32767);call tick;call axis(i,-32767);call tick
  end subroutine
  subroutine photo(name)
    character(*) name
    integer h,i
    if(.not.proof)return
    print '(a,i0,1x,a)','FRAME ',frame_no,name
    open(newunit=h,file=name//'.bgr0',access='stream',form='unformatted',status='replace')
    write(h)pic;close(h)
    do i=1,12
       write(video)pic
    enddo
  end subroutine
  subroutine pick_id(id)
    integer id,i
    do i=1,130
       if(focus>0.and.focus<=nports)then
          if(ports(1,focus)==id)then
             call tap(1);return
          endif
       endif
       call trigger(6)
    enddo
    print *,'missing control',id,ports(1,:nports)
    call expect(.false.,'focus')
  end subroutine
  subroutine command(id)
    integer id,i
    call tap(5);call expect(show_commands,'command bank')
    do i=1,24
       if(live)then
          if(running_cmd(command_no)==id)exit
       else
          if(commands(command_no)==id)exit
       endif
       call tap(15)
    enddo
    call tap(1)
  end subroutine
  subroutine choose_part(category,id)
    integer category,id
    call tap(3);call pick_id(category);call pick_id(id)
  end subroutine
  subroutine move_right(n)
    integer n,i
    do i=1,n
       call tap(15)
    enddo
  end subroutine
  subroutine type_chars(text)
    character(*) text
    integer j,h
    do j=1,len(text)
       h=index(key_rows,text(j:j))
       if(h==0)then
          call tap(4);cycle
       endif
       do while((letter-1)/10/=(h-1)/10)
          call tap(13)
       enddo
       do while(letter/=h)
          call tap(15)
       enddo
       call tap(1)
    enddo
  end subroutine
  subroutine delivery
    integer i
    do i=1,700
       if(within_reach(rack%c(2)))exit
       call buttons([15]);call tick
    enddo
    call tap(4);call pick_id(11);call pick_id(14)
    call expect(freight%bin(5)%n==1,'reader loaded')
    call tap(4)
    do i=1,800
       if(view/=running)exit
       call buttons([15,merge(1,0,px>=(sheet%plan%width-11)*tile+160.and.px<(sheet%plan%width-6)*tile)])
       call tick
    enddo
    call buttons([0]);call tick;call expect(view==cleared,'paper completion')
  end subroutine
  subroutine scale_check
    integer i,j,saved(6)
    logical good
    type(monitor_card) card
    saved=config
    do i=1,5
       do j=1,6
          config(4:5)=[i,j]
          call surface(.true.,good);call expect(good,'editor scale')
          call paint_station
          call expect(mx>=0.and.mx<sw.and.my>=0.and.my<sh,'cursor inside')
       enddo
    enddo
    config=saved;call surface(.true.,good)
    card%slot=6;call fx_prepare(card,1024,576,.false.,good)
    call expect(good,'LCD workstation')
    call paint_station;call magnify;call fx_process(ns)
    if(proof)then
       open(newunit=j,file='lcd.bgr0',access='stream',form='unformatted',status='replace')
       write(j)fx_pixels;close(j)
    endif
    call fx_release
  end subroutine
  subroutine meter_seat(label_text)
    character(*) label_text
    integer i
    integer(8) stamp,hz,finish
    call system_clock(stamp,hz)
    do i=1,10000
       call poll_seat(ns)
    enddo
    call system_clock(finish)
    print '(a,1x,a,1x,f9.3,a)','POLL',label_text,100.d0*(finish-stamp)/hz,' us'
  end subroutine
  subroutine check_config
    character(:),allocatable :: text
    integer i,j,a
    text=encode_input();call expect(decode_input(text),'config round trip')
    call expect(.not.decode_input(text(:16)),'short config')
    text(7:9)='999';call expect(.not.decode_input(text),'invalid calibration')
    text=encode_input();text(7+3*knob_count:9+3*knob_count)='999'
    call expect(.not.decode_input(text),'invalid scancode')
    text=encode_input();text(1:6)='OPR002';call expect(.not.decode_input(text),'future format')
    do i=1,99
       a=i*32767/100
       do j=-1,1
          call expect(crossed(a+j,.false.,i,1).eqv.(j>=0),'press boundary')
          call expect(crossed(a+j,.true.,100,i).eqv.(j>=0),'release boundary')
       enddo
    enddo
  end subroutine
  subroutine exercise_devices
    integer i
    call plug_in(guest,second);call tick;call tick
    call expect(size(units)>=2,'two devices')
    call tap(1)
    call axis(1,17000);call tick;call expect(held(right),'stick engages')
    call axis(1,12600);call tick;call expect(held(right),'hysteresis')
    call axis(1,9800);call tick;call expect(.not.held(right),'stick released')
    call axis(1,0);call buttons([15,1]);call tick
    call expect(held(right).and.held(space),'simultaneous jump')
    call buttons([9]);call tick;call expect(reset_start>=0,'pending reset')
    call buttons([15,9]);call tick
    ok=pad_SetJoystickVirtualButton(second,0,.true._c_bool)
    call tick
    ok=pad_DetachVirtualJoystick(identity);call pad_CloseJoystick(joy);call tick
    call expect(view==paused.and..not.any(held),'unplug while playing')
    call photo('unplugged')
    call expect(reset_start<0,'disconnect cancels reset')
    identity=guest;joy=second
    call buttons([1]);call tick;call expect(view==paused,'held on replacement')
    call buttons([0]);call tick
    call tap(2)
    call expect(view==running,'replacement pad')
    if(.not.pad_only)then
       call buttons([9]);call tick;call lose_operator
       call expect(view==paused.and.reset_start<0,'focus guard')
       call buttons([0]);call tick;call tap(2)
    endif
    call tap(7);call tap(12);call tap(1)
    call expect(view==title,'resume on another device')
  end subroutine
end program
