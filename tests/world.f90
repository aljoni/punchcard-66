! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program world_test
  use controller
  use display
  implicit none
  integer :: checks=0,i,j,k,s,t,u,v,w,x,y,ref(33,5000),m
  integer(8) :: all_bits(64,5000)
  type(volume),save :: fresh,copy
  type(layout) :: b
  type(input_run) :: run
  character(90) :: err
  character(256) :: file
  character(:),allocatable :: data,bytes
  logical ok
  logical,external::solid
  writing=.false.;root=''
  call get_command_argument(1,file)
  if(file=='--receive')then
     call get_command_argument(2,file)
     data=load_text(trim(file),max_file)
     call unpack(data,copy,.false.,err)
     call require(err==''.and.copy%n==2,'foreign recording')
     call require(packed(copy,'DECK')==data,'identical export')
     print *,'PASS foreign extended deck and proofs';stop
  endif
  data=load_text('tests/v120/oscillator.p66bay.txt',max_file)
  call unpack(data,copy,.false.,err)
  call require(err==''.and.copy%bays(1)%plan%wiring%bench,'1.2 circuit')
  call require(packed(copy,'BAY')==data,'1.2 circuit bytes')
  data=load_text('tests/v120/logic-works.p66deck.txt',max_file)
  call unpack(data,copy,.false.,err)
  call require(err==''.and.copy%n==8,'1.2 campaign')
  call require(packed(copy,'DECK')==data,'1.2 deck bytes')
  do i=1,8
     call require(check_route(copy%bays(i)%plan,copy%bays(i)%computer),'1.2 solution')
  enddo
  do i=1,4
     call action(1800+i)
     print *,i,trim(board%info%name),board%n,board%wiring%n,trim(fault(board)),won,px,py,ticks,dead,tube
     call require(fault(board)=='','example')
     call paint
     if(i<=2)then
        call require(allocated(sheet%computer%keys),'example recording')
        call require(check_route(board,sheet%computer),'example verification')
        call require(tube==1.and.death_count==0,'tube and no deaths')
        fresh%bays(i)=sheet
     endif
  enddo
  fresh%collection=.true.;fresh%n=2
  data=packed(fresh,'DECK')
  open(41,file='build/facilities.p66deck',access='stream',form='unformatted',status='replace')
  write(41)data
  close(41)
  call unpack(data,copy,.false.,err)
  call require(err=='','import '//err)
  call require(packed(copy,'DECK')==data,'round trip')
  if(file=='--capture')then
     call captures
     stop
  endif
  do j=1,2
     b=copy%bays(j)%plan;run=copy%bays(j)%computer
     do k=1,3
        call install_layout(b);call begin_tape
        config(3)=1+2*(k-1);call surface(.false.,ok)
        call require(ok,'surface')
        do t=1,len(run%keys)
           m=index(alphabet,run%keys(t:t))-1
           panx=mod(2003*t,horizon)-1000000;pany=500000-t
           zoom=12*k
           call advance(m,s)
           if(k==1)then
              ref(:,t)=[regs,falling]
              all_bits(:rack%n,t)=bits
           else
              if(mod(t,71)==0)then
                 previewing=.true.;scrollx=panx*16;scrolly=pany*16
                 call level;previewing=.false.
                 call level;call magnify
              endif
              call require(all(ref(:,t)==[regs,falling]).and.all(all_bits(:rack%n,t)==bits),'tick parity')
           endif
        enddo
        call require(won==1.and.station%id>0,'checkpoint route')
     enddo
     call install_layout(b);call begin_tape
     do t=1,len(run%keys)
        m=index(alphabet,run%keys(t:t))-1;call advance(m,s)
        if(station%id>0)exit
     enddo
     call require(available==0,'rewind origin')
     do i=1,10
        m=index(alphabet,run%keys(t+i:t+i))-1;call advance(m,s)
     enddo
     call back(10)
     call require(all([ref(:28,t),0,ref(30:,t)]==[regs,falling]).and.all(all_bits(:rack%n,t)==bits),'rewind parity')
     call watch_route(run,.true.)
     do i=1,25
        call project_frame(s)
     enddo
     call leave_film
     call require(station%id>0.and.station%state(21)==t,'watch and restore')
     dead=1
     do i=1,27
        call advance(1,s)
     enddo
     call require(all(regs==station%state).and.all(falling==station%drops),'banked registers')
     call require(all(bits==all_bits(:rack%n,t)).and.available==0,'banked devices')
  enddo
  config=default_screen;call surface(.true.,ok)
  call action(1803)
  call paint;call click(195,12)
  call require(atlas_open,'map pointer')
  call paint;call click(372,96);call map_text('1000000,8',.false.)
  call tell('THIS MUST NOT COVER THE ADDRESS');call paint
  call require(pic(40,268)==paper.or.pic(40,268)==ink,'entry colour')
  call require(pic(300,270)==paper,'no toast over coordinate field')
  hit(enter)=.true.;call step_game
  call require(gx==1000000.and.gy==8.and..not.atlas_open,'go to')
  call paint
  call action(run_test);manual(1)=1
  do t=1,71
     call run_logic
  enddo
  call require(bits(1)==1.and.bits(5)>0,'remote clock')
  call map_action(atlas);call map_action(find_key);call map_text('SWITCH',.false.)
  call map_action(submit_key)
  call require(gx==-1000006,'find switch')
  call map_action(atlas);call map_action(follow_key)
  call require(gx==-999997,'follow local output')
  call visit_chip(1);call map_action(atlas);call map_action(follow_key)
  call require(gx==999997,'follow remote output')
  call action(sim_edit)
  call action(1804)
  call paint;hit(224)=.true.;hit(ka)=.true.;call step_game
  call require(count(chosen)==959,'group selection')
  call patch_edit(copy_parts);gx=-3000000;gy=-3000000
  call patch_edit(paste_parts)
  call require(board%wiring%n==1918.and.board%wiring%m==2*clip%m,'large paste')
  call undo(-1);call require(board%wiring%n==959,'large undo')
  call undo(1);call require(board%wiring%n==1918,'large redo')
  call edit_begin;call patch_move(31,-33);call commit_edit(.true.)
  call require(minval(board%wiring%c(:1918)%y)==-3000033,'group move')
  call map_action(atlas);call map_action(mark_key);call map_text('NORTH WING',.false.);call map_action(submit_key)
  call require(note_count(board)==13,'region')
  call map_action(tag_key);call map_text('NIGHT BANK',.false.);call map_action(submit_key)
  call map_action(find_key);call map_text('NIGHT BANK',.false.);call map_action(submit_key)
  call require(.not.atlas_open.and.gx< -2000000,'named device')
  x=gx;y=gy
  call edit_begin;call patch_move(1,1);call commit_edit(.true.)
  call require(board%notes(14)%x==x+1.and.board%notes(14)%y==y+1,'name follows device')
  call patch_edit(trash)
  call require(board%notes(14)%id==0,'name becomes bookmark')
  call undo(-1)
  call require(board%notes(14)%id>0,'restore name')
  board%notes(14)%id=board%wiring%serial+1
  call require(.not.safe_layout(board),'unknown named target')
  call action(1803)
  bytes=packed(job,'BAY')
  call unpack(bytes,copy,.false.,err)
  call require(err==''.and.packed(copy,'BAY')==bytes,'remote sheet')
  k=chip_limit;chip_limit=2
  call unpack(bytes,copy,.false.,err)
  call require(err/='','local resource budget')
  chip_limit=k
  call corrupt('-1000006','-4000001')
  call corrupt('-1000006','99999999')
  call corrupt('-1000006','-0000001')
  call corrupt('-1000006','----0001')
  call new_canvas(0)
  call require(.not.arguments('999999999,0',limits(:2)),'reject overflow')
  do i=-1,1
     x=i*(horizon-40);y=-x
     do j=-4,20
        call add_part(board,component(0,1,x+j,y))
     enddo
     call add_part(board,component(0,robot,x,y-1))
     call add_part(board,component(0,outlet,x+18,y-1))
     call add_part(board,component(0,punch,x+6,y-1))
     call add_part(board,component(0,bonus,x+12,y-1))
     call put_chip(board%wiring,g_near,-x,-y,64)
     call put_chip(board%wiring,g_clock,-x+1,-y,4,2)
     call put_chip(board%wiring,g_belt,-x+2,-y-5)
     call connect(board%wiring,2,3)
     call require(fault(board)=='','boundary layout '//fault(board))
     call install_layout(board);call begin_tape
     call require(solid(px,py+1,hw,hh,0).and..not.solid(px,py,hw,hh,0),'floor contact')
     do j=1,2
        call advance(2,s);call level
        call require(material(-x+2,-y-5)==merge(4,1,j==1),'distant actuator')
     enddo
     call begin_search(board,all_tubes,1,0)
     do while(search_status==busy)
        call search_slice(256)
     enddo
     call require(search_status==solved,'solver at signed edge')
     run%keys=candidate
     call require(check_route(board,run).and.tube==1,'signed replay')
     call new_canvas(0)
  enddo
  call require(cell_of(-1)==-1.and.cell_of(-256)==-1.and.cell_of(-257)==-2,'negative edge')
  call action(1802)
  call map_action(atlas);call map_action(drop_key);call map_text('6',.false.);call map_action(submit_key)
  call install_layout(board);call begin_tape
  do j=1,150
     call advance(0,s)
     if(dead/=0)exit
  enddo
  call require(dead==1.and.j<150,'fall recovery boundary')
  call new_canvas(0);call go_xy(-1000000,-31)
  call paint;call click(200,130)
  call require(board%n==1.and.board%obj(1)%x==-1000000,'signed pointer')
  x=gx;y=gy;call wheel(1);call point_mouse(200,130,0,0,0)
  call require(gx==x.and.gy==y,'cursor zoom')
  call action(1201);call action(1103);call go_xy(-1000000,-1000000)
  call paint;call click(200,130);call action(1103);call go_xy(1000000,1000000)
  call paint;call click(200,130);call action(wire_tool)
  call go_xy(-1000000,-1000000);call click(210,135)
  call map_action(atlas);call map_action(goto_key);call map_text('1000000,1000000',.false.);call map_action(submit_key)
  call click(201,135)
  call require(board%wiring%m==1,'wire across map')
  call fit_area(.false.);call paint
  call require(atlas_open,'sparse fit')
  do i=1,5
     do j=1,6
        config(4)=i;config(5)=j;call surface(.true.,ok);call paint
        call require(ok.and.nports>10,'atlas scale')
     enddo
  enddo
  call close_map
  config=default_screen;call surface(.true.,ok)
  call paint
  call new_canvas(0)
  do i=1,8192
     call add_part(board,component(0,1,i-4096,-32))
  enddo
  call count_regions
  call require(occupied_regions==257,'signed block count')
  marks(:8192)=.true.
  call copy_marks;call paste_at(-2048,1000000)
  call require(board%n==16384.and.count(marks)==8192,'large steel assembly')
  call nudge(1,32)
  call require(board%obj(8193)%x==-2047.and.board%obj(8193)%y==1000032,'large translation')
  call cut_marks;call require(board%n==8192,'compact steel')
  call undo(-1);call require(board%n==16384.and.count(marks)==8192,'restore steel')
  call undo(1);call require(board%n==8192,'redo cut')
  call edit_begin;board%serial=99999999;call commit_edit(.false.)
  call paste_at(0,-3600000)
  call require(board%n==8192,'atomic rejection at serial limit')
  ! The full 900 slots will not fit at the minimum budget. Two different
  ! local settings must still agree on how far a recorded rewind goes.
  call new_canvas(0)
  do i=1,1300
     call put_chip(board%wiring,g_delay,i,-i,60)
  enddo
  call install_layout(board)
  k=tape_budget;tape_budget=8388608;call begin_tape;j=rewind_slots
  tape_budget=268435456;call begin_tape
  call require(rewind_slots==j.and.j>0.and.j<900,'shared tape depth')
  tape_budget=k
  call action(1802)
  board%wiring%bounds(5)=horizon
  call install_layout(board);call begin_tape
  do j=1,1100
     call advance(0,s)
  enddo
  call require(ground==0.and.available==900,'very long drop')
  dead=1
  do j=1,27
     call advance(1,s)
  enddo
  call require(dead==0.and.ground==1.and.py==sy.and.px==sx,'return from a fall beyond the tape')
  print *,'PASS extended world checks',checks
contains
  subroutine click(a,c)
    integer a,c
    call point_mouse(a,c,1,1,1);call point_mouse(a,c,1,-1,1)
  end subroutine
  subroutine corrupt(old,value)
    character(*)old,value
    integer pos,ending_at
    data=bytes
    pos=index(data,old)
    call require(pos>0,'test input')
    data(pos:pos+len(old)-1)=value
    ending_at=index(data,lf//'END ',back=.true.)
    data=data(:ending_at)//'END '//num(checkword(data(:ending_at)))//lf
    call unpack(data,copy,.false.,err)
    call require(err/=''.and.index(err,'DAMAGED')==0,'reject unsafe coordinates')
  end subroutine
  subroutine snap(name)
    character(*)name
    call paint
    open(42,file='build/'//name//'.raw',access='stream',form='unformatted',status='replace')
    write(42)pic
    close(42)
  end subroutine
  subroutine captures
    integer j
    config=default_screen;call surface(.true.,ok)
    call action(1801);call snap('floor')
    call map_action(atlas);call snap('atlas');call close_map
    call action(1802);call snap('ascent')
    call action(1804);call go_xy(-1000000,8);call snap('district')
    call map_action(atlas);call snap('index');call close_map
    config(4)=3;config(5)=2;call surface(.true.,ok)
    zoom=24;call go_xy(-1000000,13);call run_panel
    analysing=.true.;call inspect_pin(1,5);call inspect_pin(4,5);call inspect_pin(4,6)
    do j=1,150
       call run_logic
    enddo
    call snap('bank')
    call map_action(atlas);call snap('large');call close_map
    call action(sim_edit)
    config=default_screen;call surface(.false.,ok)
    call action(1802);call start_custom(workbench,.false.)
    open(43,file='build/tower.raw',access='stream',form='unformatted',status='replace')
    do j=1,360
       call advance(index(alphabet,sheet%computer%keys(j:j))-1,s)
       if(mod(j,4)/=0)cycle
       clock60=j;call paint;write(43)pic
    enddo
    close(43)
  end subroutine
  subroutine require(valid,msg)
    logical valid
    character(*)msg
    checks=checks+1
    if(.not.valid)then
       print *,trim(msg);error stop 'extended address test'
    endif
  end subroutine
end program
