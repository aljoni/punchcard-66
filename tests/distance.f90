! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! The same clocked stations and terrain in every trial. Only coordinates vary.
program separation
  use display
  implicit none
  integer,parameter :: gaps(*)=[0,1000,1000000,3000000],n=4096,iterations=2400
  integer i,q,x,y,s,d,g,t,bank_x,mem,words
  integer(8) hz,t0,t1,t2,t3,recent,total,worst
  integer(8) baseline(n,iterations)
  type(volume),save :: decoded
  character(:),allocatable :: text
  character(90) err
  writing=.false.;root=''
  print '(a)','gap ticks/s mean_us max_us index_bytes tape_bytes file_bytes save_ms load_ms paint_ms'
  do g=1,size(gaps)
     call blank_job;call begin_panel;call setup_board
     patching_mode=.true.;d=gaps(g)
     associate(r=>board%wiring)
       r%bench=.true.;r%wide=.true.
       if(.not.reserve(r,n,n,.true.))error stop 'reserve circuit'
       if(.not.reserve_parts(board,n))error stop 'reserve steel'
       do i=1,n
          q=mod(i-1,n/2)
          bank_x=merge(64+d,0,i>n/2)
          x=bank_x+mod(q,64);y=q/64
          call add_part(board,component(0,1,x,y+40))
          if(i<=n/2)then
             call put_chip(r,g_clock,x,y,4+mod(q,53),2)
          else
             call put_chip(r,g_count,x,y,4)
             call connect(r,i-n/2,i)
          endif
       enddo
       call system_clock(t0,hz);text=packed(job,'BAY');call system_clock(t1)
       call unpack(text,decoded,.false.,err);call system_clock(t2)
       if(err/=''.or.len(text)==0)error stop 'distance import'
       if(packed(decoded,'BAY')/=text)error stop 'distance round trip'
       call run_panel
       if(.not.live.or.rack%n/=n)error stop 'incomplete circuit'
       if(material(64+d,40)/=1)error stop 'missing remote terrain'
       mem=12*(terrain%mask+flags%mask+2)
       words=8*words_used*rewind_slots
       total=0;worst=0
       do t=1,iterations
          call system_clock(t3)
          call advance(1,s)
          call system_clock(recent);recent=recent-t3
          total=total+recent;worst=max(worst,recent)
          if(g==1)then
             baseline(:,t)=bits
          else
             if(any(bits/=baseline(:,t)))error stop 'wire length changed the simulation'
          endif
       enddo
       call back(60)
       if(any(bits/=baseline(:,iterations-60)))error stop 'distance rewind'
       call action(sim_edit);call go_xy(75+d,12);call paint
       call system_clock(t3)
       do i=1,40
          call paint
       enddo
       call system_clock(recent)
       print '(i0,3(1x,f0.3),3(1x,i0),3(1x,f0.3))',d,real(iterations,8)*hz/total,1.e6_8*total/hz/iterations,&
            1.e6_8*worst/hz,mem,words,len(text),1.e3_8*(t1-t0)/hz,1.e3_8*(t2-t1)/hz,25._8*(recent-t3)/hz
     end associate
  enddo
end program
