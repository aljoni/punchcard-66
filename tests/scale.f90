! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Offline measurements. No timing value feeds the simulation.
program measure
  use display
  implicit none
  integer,parameter :: sizes(*)=[384,1024,4096,16384,65536,131072]
  character(11),parameter :: workload(*)=[character(11)::'idle','oscillator','dense','memory','chain','fanout','independent']
  integer i,j,k,n,t,m,s,f,pass,iter,stat
  integer(8) hz,total,peak,before_tick,after_tick,rendered,reading,saving,recent
  integer(8),allocatable :: checkpoint(:)
  type(volume),save :: reread
  character(:),allocatable :: bytes
  character(64) err
  logical ok
  call configure_budget
  writing=.false.; root=''
  print '(a)','chips workload leads samples ticks_s mean_us max_us state_KiB rewind_KiB depth edit_ms save_ms load_ms'
  do j=1,size(sizes)
     n=sizes(j)
     if(n>chip_limit) cycle
     do k=1,size(workload)
        call blank_job; call begin_panel; call setup_board
        patching_mode=.true.
        associate(w=>board%wiring)
          w%bench=.true.; w%cols=512; w%rows=max(14,(n+511)/512)
          if(.not.reserve(w,n,4*n,.true.)) error stop 'capacity'
          do i=1,n
             select case(k)
             case(1)
                m=g_low
             case(2,5)
                m=g_not
             case(3)
                m=g_xor
             case(4)
                m=merge(g_count,g_delay,mod(i,2)==0)
                if(mod(i,4)==1) m=g_clock
             case(6)
                m=merge(g_clock,g_buf,i==1)
             case(7)
                m=merge(g_rise,g_clock,mod(i,2)==0)
             end select
             call put_chip(w,m,mod(i-1,512),2+(i-1)/512)
             if(m==g_delay) w%c(i)%arg=60
             if(m==g_xor) then
                w%c(i)%arg=4; w%c(i)%initial=mod(i,2)
             endif
          enddo
          do i=1,n
             select case(k)
             case(2)
                call connect(w,i,i)
             case(3)
                do f=1,4
                   call connect(w,mod(i+f-2,n)+1,i,f,f)
                enddo
             case(4)
                if(w%c(i)%k/=g_clock) call connect(w,i-1,i)
             case(5)
                if(i>1) call connect(w,i-1,i)
             case(6)
                if(i>1) call connect(w,1,i)
             case(7)
                if(mod(i,2)==0) call connect(w,i-1,i)
             end select
          enddo
          call system_clock(before_tick,hz)
          bytes=packed(job,'BAY')
          call system_clock(after_tick)
          saving=after_tick-before_tick
          if(len(bytes)==0) error stop 'encode'
          call unpack(bytes,reread,.false.,err)
          call system_clock(before_tick)
          reading=before_tick-after_tick
          if(err/=''.or.reread%bays(1)%plan%wiring%n/=n) error stop 'decode'
          if(packed(reread,'BAY')/=bytes) error stop 'round trip'
          if(n==65536.and.k==3) then
             ok=store_text('build/dense.p66bay',bytes,.true.)
             if(.not.ok) error stop 'write dense'
          endif
          call run_panel
          if(.not.live.or.rack%n/=n) error stop 'lost components'
          total=0; peak=0; iter=max(120,min(1200,6000000/n))
          do t=1,iter
             call system_clock(before_tick)
             call advance(1,s)
             call system_clock(after_tick)
             recent=after_tick-before_tick
             total=total+recent; peak=max(peak,recent)
          enddo
          checkpoint=bits
          f=min(available,90)
          call back(f)
          do t=1,f
             call advance(1,s)
          enddo
          if(any(bits/=checkpoint).or.ticks/=iter) error stop 'divergent rewind'
          call action(sim_edit)
          call paint
          call system_clock(before_tick)
          do t=1,10
             call paint
          enddo
          call system_clock(after_tick)
          rendered=after_tick-before_tick
          print '(i0,1x,a,2(1x,i0),3(1x,f0.3),3(1x,i0),3(1x,f0.3))',n,trim(workload(k)),w%m,iter,&
              real(iter,8)*hz/total,1.e6_8*total/hz/iter,1.e6_8*peak/hz,(128*n+32*w%m)/1024,&
              (8*words_used*rewind_slots+108000)/1024,rewind_slots,100._8*rendered/hz,1000._8*saving/hz,1000._8*reading/hz
          flush(6)
        end associate
     enddo
  enddo
end program
