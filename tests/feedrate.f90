! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Wall-clock measurements of complete simulation, drawing and codec passes.
program feedrate
  use display
  implicit none
  integer i,j,k,m,h,n,span,ev,f,units(5),q,bytes0
  integer(8) hz,a,b,c,d,dt,worst,render_ns
  real(8) us
  character(:),allocatable :: text
  character(72) err
  character(12) name
  type(volume),save :: reload
  type(bundle) parcel
  logical ok
  writing=.false.;root=''
  call surface(.false.,ok)
  call system_clock(a,hz)
  us=1000000._8/hz
  units=[1,32,256,1024,2048]
  print '(a)','load pairs span media_B encoded_B save_ms load_ms tick_us max_us paint_us paper_log_B packed_rewind_B'
  do k=1,6
     do m=1,merge(1,5,k<3)
        n=units(m);span=merge(2000000,16,k==5)
        call blank_job;call begin_panel;call setup_board
        patching_mode=.true.
        associate(r=>board%wiring)
          r%bench=.true.;r%wide=.true.
          if(.not.reserve(r,3*n,13*n,.true.))error stop 'rack size'
          if(k<=2)then
             name=merge('cards','tapes',k==1)
             call put_chip(r,merge(g_reader,g_tread,k==1),4,7,2)
             if(k==1)then
                call seed_stock(r,1,1,blank_pack(card_form,max_pile))
             else
                call seed_stock(r,1,2,blank_pack(loops,max_roll))
             endif
          else
             allocate(r%stock(n*merge(1,2,k==6)))
             parcel=blank_pack(card_form,1)
             do j=1,80
                call imprint(parcel,1,j,mod(683*j,4096))
             enddo
             do i=1,n
                f=r%n+1
                call put_chip(r,g_reader,3,i+2,merge(1,2,k==3))
                r%stock(i)=consignment(f,2,parcel)
                if(k==6)then
                   name='sorter'
                   call put_chip(r,g_bin,14,i+2);call put_chip(r,g_bin,17,i+2)
                   call connect(r,f,f,5,1,1);call connect(r,f,f+1,1,5,1);call connect(r,f,f+2,1,5,2)
                else
                   name='copier'
                   if(k==3)name='edge-idle'
                   call put_chip(r,g_punch,3+span,i+2,merge(1,2,k==3))
                   r%stock(n+i)=consignment(f+1,2,blank_pack(card_form,1))
                   do j=1,12
                      call connect(r,f,f+1,6+j,mod(j-1,4)+1,j)
                   enddo
                endif
             enddo
          endif
          call system_clock(a);text=packed(job,'BAY');call system_clock(b)
          call unpack(text,reload,.false.,err);call system_clock(c)
          if(err/='')error stop 'codec'
          call run_panel
          if(.not.live)error stop 'cannot operate'
          bytes0=freight%used
          dt=0;worst=0
          do i=1,160
             call system_clock(d);call advance(1,ev);call system_clock(render_ns)
             dt=dt+render_ns-d;worst=max(worst,render_ns-d)
          enddo
          call paint
          call system_clock(d)
          do i=1,30
             call paint
          enddo
          call system_clock(render_ns)
          print '(a12,4(1x,i0),5(1x,f12.3),2(1x,i0))',name,n,span,bytes0,len(text),&
               (b-a)*us/1000,(c-b)*us/1000,dt*us/160,worst*us,(render_ns-d)*us/30,&
               journal%bytes,8*words_used*rewind_slots
          call back(160)
          if(freight%used/=bytes0.or.ticks/=0)error stop 'benchmark rewind'
          call action(sim_edit)
        end associate
     enddo
  enddo
end program
