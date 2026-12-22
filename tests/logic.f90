! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program logic_test
  use controller
  use display
  implicit none
  type(volume),save :: original,clone
  type(layout) b
  type(patch) r,q
  type(input_run) route
  integer :: assertions=0,seed=1731,successes=0
  integer(8),save :: trace(64,0:900)
  character(90) err
  character(256) arg
  character(:),allocatable :: data
  integer i,j,k,u,v,t,s,expected
  logical ok
  writing=.false.; root=''
  call get_command_argument(1,arg)
  if(arg=='--capture') then
     call captures
     stop
  endif
  if(arg=='--receive') then
     call get_command_argument(2,arg)
     call unpack(load_text(trim(arg),max_file),clone,.false.,err)
     call require(err==''.and.clone%bays(1)%plan%wiring%bench,'foreign bench')
     call counter_test(clone%bays(1)%plan)
     print *, 'PASS imported oscillator and counter'
     stop
  endif
  call unpack(load_text('tests/v110/slot-01.p66.txt',max_file),clone,.true.,err)
  call require(err==''.and.verification(clone%bays(1))==creator_bay,'legacy proof')
  call unpack(load_text('tests/v110/slot-02.p66.txt',max_file),clone,.true.,err)
  call require(err==''.and.clone%n==2.and.clone%collection,'legacy campaign')
  call unpack(load_text('tests/v110/old.p66run.txt',max_file),clone,.false.,err)
  call require(err=='','legacy run')
  call unpack(load_text('tests/v110/old.p66bay.txt',max_file),clone,.false.,err)
  call require(err=='','legacy bay')
  call truth_tables
  call networks
  call sequential
  call sensors
  call tools_test
  call examples
  call corruption
  call campaign
  call stress
  call display_tests
  print '(a,i0)','PASS Logic Works checks ',assertions
contains
  subroutine require(pass,what)
    logical pass
    character(*) what
    if(.not.pass) then
       print *,what,assertions
       error stop 'logic regression'
    endif
    assertions=assertions+1
  end subroutine
  integer function random_index(ceiling)
    integer ceiling
    seed=int(mod(int(seed,8)*48271,2147483647_8))
    random_index=1+mod(seed,ceiling)
  end function
  ! Reference model uses a sum of separate Boolean inputs, no compiled nets.
  integer function truth(kind,total,arity)
    integer kind,total,arity
    logical yes
    select case(kind)
    case(1)
       yes=total==arity
    case(2)
       yes=total>0
    case(3)
       yes=total==0
    case(4)
       yes=total/=arity
    case(5)
       yes=total==0
    case(6)
       yes=total==1.or.total==3
    case(7)
       yes=total==0.or.total==2.or.total==4
    case default
       yes=total==1
    end select
    truth=merge(1,0,yes)
  end function
  subroutine turn_on(patchboard)
    type(patch) patchboard
    call require(safe_patch(patchboard,64),'valid test patch')
    call mount(patchboard); call begin_tape
  end subroutine
  subroutine truth_tables
    integer n
    call start(1)
    do k=1,8
       do n=minimum(k),maximum(k)
          do u=0,2**n-1
             r=patch()
             call put_chip(r,k,8,8,n)
             do j=1,n
                call put_chip(r,merge(g_high,g_low,btest(u,j-1)),2,j+3)
                call connect(r,j+1,1,j,j)
             enddo
             call turn_on(r)
             call require(bits(1)==0,'no premature evaluation')
             call clock_board(0)
             call require(bits(1)==truth(k,popcnt(u),n),'truth table')
          enddo
       enddo
    enddo
  end subroutine
  subroutine networks
    integer a,n,drivers(4,32),model(32),following(32),prior(32,80),ring(3)
    r=patch()
    call put_chip(r,g_high,3,7); call put_chip(r,g_low,3,12)
    call put_chip(r,g_joint,6,9); call put_chip(r,g_buf,9,7)
    call put_chip(r,g_buf,9,12); call put_chip(r,g_buf,12,9)
    call put_chip(r,g_buf,12,11)
    call connect(r,1,3); call connect(r,2,3,1,2); call connect(r,3,4)
    call connect(r,3,5,1,3); call connect(r,4,6,1,4)
    call turn_on(r); call clock_board(0)
    call require(all(bits(4:7)==[1,1,0,0]),'OR, junction, disconnected pin and latency')
    call clock_board(0); call require(bits(6)==1,'second stage')
    q=r; q%l(1)%bend=1; q%l(2)%ch=4; q%l(:5)=q%l(5:1:-1)
    call require(same_patch(r,q),'rerouted topology')
    q%l(1)%dst=7
    call require(.not.same_patch(r,q),'different destination')
    r=patch()
    do i=1,4
       call put_chip(r,merge(g_high,g_low,mod(i,2)==0),2,2+i*2)
       call put_chip(r,g_buf,20,12-i*2)
       call connect(r,i*2-1,i*2,1,i)
    enddo
    call turn_on(r); call clock_board(0)
    call require(all(bits(2:8:2)==[0,1,0,1]),'crossing channels')
    r=patch()
    do i=1,3
       call put_chip(r,g_not,i*2,6)
    enddo
    do i=1,3
       call connect(r,i,1+mod(i,3))
    enddo
    call turn_on(r)
    do i=1,100
       call clock_board(0); call require(all(bits(:3)==mod(i,2)),'inverter ring')
    enddo
    do a=1,32
       r=patch()
       do i=1,32
          k=random_index(8); model(i)=random_index(2)-1
          call put_chip(r,k,i-1,7,initial=model(i))
       enddo
       do i=1,32
          do j=1,inputs(r%c(i))
             drivers(j,i)=random_index(32)
             call connect(r,drivers(j,i),i,j,random_index(4))
          enddo
       enddo
       call turn_on(r)
       do t=1,80
          do i=1,32
             n=inputs(r%c(i))
             following(i)=truth(r%c(i)%k,sum(model(drivers(:n,i))),n)
          enddo
          model=following; prior(:,t)=model
          call clock_board(0)
          call require(all(bits(:32)==model),'seeded reference network')
       enddo
       q=r; q%c(:32)=r%c(32:1:-1); q%l(:r%m)=r%l(r%m:1:-1)
       call require(same_patch(r,q),'permutation')
       call turn_on(q)
       do t=1,80
          call clock_board(0)
          call require(all(bits(32:1:-1)==prior(:,t)),'reverse traversal')
       enddo
    enddo
  end subroutine
  subroutine sequential
    integer,parameter :: parts(9)=[g_sr,g_d,g_timer,g_pulse,g_delay,g_toggle,g_rise,g_fall,g_count]
    r=patch()
    do i=1,3
       call put_chip(r,g_button,2,3+i)
    enddo
    do i=1,9
       call put_chip(r,parts(i),i+3,6)
       if(i>=3.and.i<=5) r%c(i+3)%arg=3
       do j=1,inputs(r%c(i+3))
          call connect(r,j,i+3,j,j)
       enddo
    enddo
    call put_chip(r,g_clock,16,8,7,2,3)
    call turn_on(r)
    do t=1,12
       manual(1)=merge(1,0,t<=3)
       manual(2)=merge(1,0,t==6)
       call clock_board(0)
       call require(btest(bits(13),0).eqv.(mod(3+t,7)<2),'clock phase')
       call require(btest(bits(4),0).eqv.(t>=2.and.t<7),'SR memory')
       call require(btest(bits(6),0).eqv.(t==4),'on delay')
       call require(btest(bits(7),0).eqv.(t>=2.and.t<=4),'pulse length')
       call require(btest(bits(8),0).eqv.(t>=4.and.t<=6),'delay line')
       call require(btest(bits(9),0).eqv.(t>=2.and.t<7),'toggle and reset')
       call require(btest(bits(10),0).eqv.(t==2),'rising edge')
       call require(btest(bits(11),0).eqv.(t==5),'falling edge')
       call require(btest(bits(12),0).eqv.(t>=2.and.t<7),'counter')
    enddo
    manual(:2)=1; call clock_board(0); call clock_board(0)
    call require(bits(4)==0.and.btest(bits(5),0),'SR reset wins, D samples simultaneously')
    manual(3)=1; call clock_board(0); call clock_board(0)
    call require(bits(5)==0,'D reset')
    r%bench=.true.; b=layout(); b%wiring=r; call install_layout(b)
    call begin_tape
    do t=1,900
       manual(:3)=[mod(t,2),mod(t,3)/2,mod(t,5)/4]
       call advance(1,s); trace(:r%n,t)=bits(:r%n)
    enddo
    call back(900); call require(ticks==0.and.available==0,'full rewind')
    do t=1,900
       manual(:3)=[mod(t,2),mod(t,3)/2,mod(t,5)/4]
       call advance(1,s)
       call require(all(bits(:r%n)==trace(:r%n,t)),'all sequential registers after rewind')
    enddo
  end subroutine
  subroutine sensors
    integer(2) audio(800)
    call example(b,2)
    associate(w=>b%wiring)
      call put_chip(w,g_plate,2,14); call put_chip(w,g_core,7,14)
      call put_chip(w,g_card,3,4); call put_chip(w,g_tube,4,4); call put_chip(w,g_socket,16,14)
      call put_chip(w,g_near,3,14); call put_chip(w,g_ray,1,14); call put_chip(w,g_body,1,13)
      call put_chip(w,g_high,1,4); call put_chip(w,g_belt,19,11); call connect(w,9,10); call connect(w,9,10,2)
      call put_chip(w,g_door,8,14); call put_chip(w,g_spike,2,13); call connect(w,9,12)
      call put_chip(w,g_tone,3,5); call connect(w,9,13)
    end associate
    call install_layout(b); call clock_board(0)
    call require(all(bits(:8)==[1,1,0,0,0,1,1,0]),'physical sensors')
    call require(deck(19,11)==5.and.deck(8,14)==1,'reverse tape and door')
    phase=1; tube=1; plug(1)=1; bx(1)=8*tile+128; call clock_board(0)
    call require(all(bits(3:5)==1).and.deck(8,14)==0,'collectibles, socket, core interlock')
    px=bx(1); bx(1)=2000; call clock_board(0)
    call require(deck(8,14)==0,'player interlock')
    px=2*tile+128; py=14*tile; call check_live
    call require(dead==1,'lethal tile')
    audio=0; call mix_tones(audio)
    call require(any(audio/=0).and.maxval(abs(int(audio)))<=1500,'limited tone')
    call example(b,3)
    call put_chip(b%wiring,g_lift,7,14)
    call install_layout(b); call clock_board(0)
    call require(bits(1)==0,'motor stopped')
    call put_chip(b%wiring,g_high,3,5); call connect(b%wiring,2,1)
    call install_layout(b); call clock_board(0)
    call require(bits(1)==3,'motor running')
  end subroutine
  subroutine pointer(x,y,edge)
    integer x,y,edge
    call point_mouse(canvas_x+x,canvas_y+y,1,edge,1)
  end subroutine
  subroutine place_at(x,y)
    integer x,y
    call pointer(12*x+6,12*(y-2)+6,1); call pointer(12*x+6,12*(y-2)+6,-1)
  end subroutine
  subroutine pull(x,y,u,v,port)
    integer x,y,u,v,port
    call action(wire_tool)
    call pointer(x*12+11,12*(y-2)+port,1)
    call pointer(u*12+1,12*(v-2)+5,0)
    call pointer(u*12+1,12*(v-2)+5,-1)
  end subroutine
  subroutine tools_test
    call action(lab_menu); call action(1201)
    do i=1,5
       call action(stretch_x); call action(stretch_y)
    enddo
    call require(board%wiring%cols==1024.and.board%wiring%rows==448,'expanded workspace')
    panx=900; pany=400; call clamp_camera; call action(1103); call place_at(10,8)
    call require(board%wiring%c(1)%x==910.and.board%wiring%c(1)%y==406,'panned placement')
    call paint
    call action(1201)
    call action(1152); call action(1103); call place_at(5,8)
    call pull(5,8,5,8,6)
    call require(board%wiring%m==1,'self patch by mouse')
    call action(earlier); call require(board%wiring%m==0,'undo wire')
    call action(later); call require(board%wiring%m==1,'redo wire')
    call action(run_test); call action(sim_hold)
    do t=1,16
       call action(sim_step); call step_game; call paint
       call require(bits(1)==mod(t,2).and.ticks==t,'visible single step oscillator')
    enddo
    call action(sim_back); call require(ticks==15.and.bits(1)==1,'rewind oscillator')
    call action(sim_hold); call step_game
    call require(ticks==16.and.bits(1)==0,'resume oscillator')
    call action(sim_edit); call action(1153); call action(1118); call place_at(12,8)
    call pull(5,8,12,8,6)
    do i=1,4
       call action(1138); call place_at(21,3*i+1); call action(1160+i)
       call pull(12,8,21,3*i+1,3*i-2)
    enddo
    call require(board%wiring%m==6,'four branches')
    call counter_test(board)
    data=packed(job,'BAY')
    ok=store_text('build/oscillator.p66bay',data,.true.)
    call require(ok,'export bench')
    call unpack(data,clone,.false.,err)
    call require(err==''.and.packed(clone,'BAY')==data,'load bench')
    call counter_test(clone%bays(1)%plan)
    call action(select_chip)
    call pointer(1,1,1); call pointer(270,166,0); call pointer(270,166,-1)
    call require(count(chosen)==6,'marquee')
    call action(copy_parts); gx=6; gy=3
    call action(paste_parts)
    call require(board%wiring%n==12.and.board%wiring%m==12,'assembly copy')
    call require(all(board%wiring%l(7:12)%src>6).and.all(board%wiring%l(7:12)%dst>6),'isolated copy')
    call action(trash); call require(board%wiring%n==6.and.board%wiring%m==6,'assembly delete')
    call action(earlier); call require(board%wiring%n==12,'assembly undo')
    call action(later)
    call require(board%wiring%n==6.and.board%wiring%m==6,'redo delete')
    data=packed(job,'BAY')
    call action(select_chip); call place_at(5,8); call action(spin)
    call require(board%wiring%c(1)%rot==1,'rotation')
    call pointer(66,78,1); call pointer(90,78,0); call pointer(90,78,-1)
    call require(board%wiring%c(1)%x==7.and.board%wiring%m==6,'connected drag')
    call action(earlier); call action(earlier)
    call require(packed(job,'BAY')==data,'exact undo')
    call begin_search(board,1,1,0); call require(search_status==invalid,'no bench proof')
    dirty=.false.; call action(go_back)
  end subroutine
  subroutine counter_test(plan)
    type(layout) plan
    integer j,t
    call install_layout(plan); call begin_tape
    do t=1,64
       call advance(1,s); trace(:6,t)=bits(:6)
       call require(iand(bits(2),15_8)==mod(t/2,16),'counter period')
       do j=1,4
          call require(bits(2+j)==ibits(t/2,j-1,1),'counter lamp')
       enddo
    enddo
    call back(54)
    do t=11,64
       call advance(1,s)
       call require(all(bits(:6)==trace(:6,t)),'counter exact rewind')
    enddo
    call require(bits(2)==16,'counter overflow')
  end subroutine
  subroutine examples
    do i=1,size(sample_names)
       call project_card(original%bays(1)%plan,i)
       call require(fault(original%bays(1)%plan)=='','example structure')
       data=packed(original,'BAY')
       call unpack(data,clone,.false.,err)
       call require(err==''.and.packed(clone,'BAY')==data,'bench round trip')
       call install_layout(clone%bays(1)%plan)
       do t=1,240
          if(i==5.and.t>=10.and.t<=14) manual(1)=1
          call clock_board(0)
          if(i==9) call require(count(bits(2:6:2)>0)==1,'traffic sequence')
          if(i==4) call require(bits(1)==mod(t,2),'feedback')
          if(i==10) call require(bits(4)==iand(bits(3),15_8),'display')
       enddo
       if(i==5) call require(bits(3)==0.and.bits(4)==1,'stable NOR latch')
       if(i==6.or.i==7) then
          do u=0,7
             call power_on
             manual(1)=ibits(u,0,1); manual(2)=ibits(u,1,1)
             if(i==7) manual(5)=ibits(u,2,1)
             do t=1,6
                call clock_board(0)
             enddo
             expected=popcnt(iand(u,merge(7,3,i==7)))
             call require(bits(rack%n-1)+2*bits(rack%n)==expected,'adder')
          enddo
       endif
    enddo
  end subroutine
  subroutine corruption
    call project_card(original%bays(1)%plan,8)
    r=original%bays(1)%plan%wiring
    do i=1,11
       q=r
       select case(i)
       case(1)
          q%l(1)%src=99999
       case(2)
          q%c(2)%id=q%c(1)%id
       case(3)
          q%c(1)%arg=0
       case(4)
          q%c(1)%rot=4
       case(5)
          q%l(3)%op=5
       case(6)
          q%l(1)%ip=0
       case(7)
          q%c(1)%duty=99999
       case(8)
          q%l(1)%ch=5
       case(9)
          q%l(1)%bend=2
       case(10)
          q%c(3)%arg=99999999
       case(11)
          q%c(4)%k=size(device)+1 ! first unknown device, including paper stations
       end select
       original%bays(1)%plan%wiring=q
       call unpack(packed(original,'BAY'),clone,.false.,err)
       call require(err/='','invalid wire or part')
    enddo
    q%n=chips+1; call require(.not.safe_patch(q,32),'chip limit')
    q=r; q%m=leads+1; call require(.not.safe_patch(q,32),'lead limit')
    data=packed(original,'BAY'); data(11:11)='3'
    call unpack(data,clone,.false.,err); call require(err/='','incompatible simulation')
  end subroutine
  subroutine campaign
    integer n
    call works_index
    call require(job%n==8,'campaign length')
    do i=1,job%n
       associate(p=>job%bays(i))
         call require(fault(p%plan)=='','puzzle structural')
         if(.not.allocated(p%computer%keys)) print *,'Missed route',i,ticks,px/256,py/256,dead,phase,tube
         call require(allocated(p%computer%keys),'recorded route')
         call require(check_route(p%plan,p%computer),'campaign replay')
         call require(tube==1.and.death_count==0,'tube and no deaths')
         call begin_search(p%plan,all_tubes,2,0)
         do while(search_status==busy)
            call search_slice(128)
         enddo
         call require(search_status==solved.or.search_status==limited,'bounded result')
         if(search_status==solved) then
            route%keys=candidate
            call require(check_route(p%plan,route),'solver replay')
            call require(route%prize==1,'solver tube')
            successes=successes+1
         endif
         print '(a,7(1x,i0))','WORKS level demo status ms examined retained bytes',i,len(p%computer%keys),&
              search_status,search_ms,examined,peak_nodes,budget_bytes
       end associate
    enddo
    call require(successes>=1,'at least one independent solution')
    data=packed(job,'DECK'); call unpack(data,clone,.false.,err)
    call require(err==''.and.packed(clone,'DECK')==data,'wired campaign round trip')
    ok=store_text('build/logic-works.p66deck',data,.true.)
    call require(ok,'write deck')
    call action(1301)
    do t=1,50
       call advance(2,s)
    enddo
    trace(:rack%n,1)=bits(:rack%n)
    call solution
    do t=1,100
       call step_game
    enddo
    call leave_film
    call require(all(bits(:rack%n)==trace(:rack%n,1)).and.ticks==50,'restore after H')
    call exit_custom
    call action(1401); sheet%computer=clone%bays(1)%computer
    call edit_begin; board%wiring%l(1)%bend=1; call commit_edit(.true.)
    call require(allocated(sheet%computer%keys),'routing keeps proof')
    call edit_begin; board%wiring%c(1)%initial=1; call commit_edit(.true.)
    call require(.not.allocated(sheet%computer%keys),'logic invalidates proof')
    do t=1,60
       call step_game
    enddo
    call require(failure_tick>0,'failed revalidation')
    call undo(-1)
    call require(allocated(sheet%computer%keys),'undo restores machine proof')
  end subroutine
  subroutine stress
    integer n,counts(3),j,mem
    integer(8) tick0,tick1,hz,delta
    counts=[32,128,384]
    do j=1,3
       n=counts(j)
       call blank_job; call begin_panel; call setup_board
       board%width=64; patching_mode=.true.; board%wiring%bench=.true.
       associate(w=>board%wiring)
         do i=1,n
            k=merge(g_delay,g_count,mod(i,2)==0)
            if(mod(i,4)<2) k=g_not
            call put_chip(w,k,mod(i-1,64),2+(i-1)/64)
            if(k==g_delay) w%c(i)%arg=60
            call connect(w,i,i,1,1+mod(i,4))
         enddo
         do i=n+1,min(leads,n*3)
            call connect(w,mod(i, n)+1,mod(i+3,n)+1,1,mod(i,4)+1)
         enddo
         call run_panel
         call require(live,'large bench')
         call system_clock(tick0,hz)
         do t=1,3600
            call advance(1,s)
         enddo
         call system_clock(tick1)
         delta=tick1-tick0
         call back(900); call require(ticks==2700,'bounded rewind')
         call system_clock(tick0)
         do t=1,30
            call paint
         enddo
         call system_clock(tick1)
         mem=words_used*8*rewind_slots+4*nreg*900
         print '(a,2i6,2f11.3,i10)','BENCH chips wires us/tick ms/frame tape bytes ',n,w%m,&
            real(delta)*1.e6/hz/3600,real(tick1-tick0)*1000/hz/30,mem
         call action(sim_edit)
       end associate
    enddo
  end subroutine
  subroutine display_tests
    integer m,z,h,pass,g,base(nreg,900),old_view,pattern
    integer,parameter :: expected_masks(0:15)=[63,6,91,79,102,109,125,7,127,111,119,124,57,94,121,113]
    integer,parameter :: sample_x(0:6)=[0,2,2,0,-2,-2,0],sample_y(0:6)=[-4,-2,2,4,2,-2,0]
    character(7) cfg
    logical allocated_ok
    old_view=view
    do g=0,15
       call draw_chip(standard_chip(g_digit,0,0),42,42,24,g,.false.)
       pattern=0
       do m=0,6
          if(pic(42+sample_x(m),42+sample_y(m))==lemon)pattern=ibset(pattern,m)
       enddo
       call require(pattern==expected_masks(g),'seven-segment raster')
    enddo
    config=[2,5,6,7,3,2]; cfg=encode_screen()
    call decode_screen('A100901'); call require(all(config==default_screen),'bad screen config')
    call decode_screen(cfg); call require(encode_screen()==cfg,'settings round trip')
    call works_index
    associate(p=>job%bays(8))
      do pass=1,7
         config(3:4)=pass
         call surface(.false.,allocated_ok)
         call require(allocated_ok.and.sw==512.and.sh==288,'classic camera')
         view=running; call install_layout(p%plan); call begin_tape
         do g=1,len(p%computer%keys)
            m=index(alphabet,p%computer%keys(g:g))-1
            call advance(m,h)
            if(mod(g,40)==0)then
               call paint; call magnify
            endif
            if(pass==1)then
               base(:,g)=regs; trace(:rack%n,g)=bits(:rack%n)
            else
               call require(all(regs==base(:,g)).and.all(trace(:rack%n,g)==bits(:rack%n)),'display affects tick')
            endif
         enddo
         call require(won==1.and.tube==1,'display replay')
      enddo
    end associate
    call action(1201)
    call action(stretch_x); call action(stretch_y)
    do pass=1,7
       config(4)=pass
       do z=1,6
          config(5)=z
          call surface(.true.,allocated_ok)
          call require(allocated_ok.and.sw>=512.and.sh>=288,'desk surface')
          call paint; call magnify
          call point_mouse(456+extra_x,54,1,1,1)
          call require(group_no==2,'resized dock')
          call action(togglemode); call paint; call magnify
          call action(togglemode); group_no=1
       enddo
    enddo
    config=[1,3,1,3,2,1]; call surface(.true.,allocated_ok)
    call action(1103); call place_at(47,21)
    call require(board%wiring%n==1,'extended canvas')
    call run_panel
    panx=0; pany=2; zoom=24; call clamp_camera
    call require(board%wiring%c(1)%x*zoom>cw,'gate outside viewport')
    call step_game; call paint
    call require(bits(1)==1,'offscreen inverter evaluated')
    call action(sim_edit)
    config=default_screen; call surface(.false.,allocated_ok)
    view=old_view
  end subroutine
  subroutine captures
    call snap('front')
    call open_settings; call snap('settings'); call settings_action(1602)
    call action(lab_menu); call snap('menu')
    call action(1208); call snap('design')
    call action(run_test)
    do i=1,230
       call step_game
    enddo
    call snap('run')
    config(4:5)=[3,2]; call surface(.true.,ok)
    call fit_sheet; call action(clear_trace)
    call inspect_pin(1,5); call inspect_pin(2,5)
    do i=5,8
       call inspect_pin(3,i)
    enddo
    do i=1,200
       call step_game
    enddo
    call snap('wide')
    call action(sim_edit); call snap('drawer')
    call action(togglemode); call snap('builder')
    config=default_screen; call surface(.false.,ok); zoom=12
    call action(sim_edit); dirty=.false.; call action(go_back)
    call action(works); call snap('list')
    call action(1301); call snap('bay')
    call solution
    open(75,file='build/logic.bgr0',form='unformatted',access='stream',status='replace')
    do i=1,240
       call step_game
       if(mod(i,4)==0) then
          call paint; write(75) pic
       endif
    enddo
    close(75)
    call exit_custom
    call action(1208); call action(run_test)
    open(75,file='build/count.bgr0',form='unformatted',access='stream',status='replace')
    do i=1,480
       call step_game
       if(mod(i,4)==0) then
          call paint; write(75) pic
       endif
    enddo
    close(75)
  end subroutine
  subroutine snap(name)
    character(*) name
    call paint
    open(76,file='build/'//name//'.raw',form='unformatted',access='stream',status='replace')
    write(76) pic
    close(76)
  end subroutine
end program
