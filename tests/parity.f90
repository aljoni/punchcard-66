! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Optional deeper differential test. Run both tours with rewind at several
! resolutions. Compare the live machine, flag and tape writes on every tick.
program playback_parity
  use display
  implicit none
  integer(8),allocatable :: reference(:,:),observed(:),bank(:),final_ring(:,:)
  character(:),allocatable :: keys
  integer i,t,m,s,pass,slot_no,compared
  logical ok
  type(monitor_card) monitor
  writing=.false.;root='';compared=0
  do i=1,2
     call action(1800+i)
     associate(r=>sheet%computer%keys)
       ! The first three ordinary inputs must replay after a three-tick rewind.
       keys=r(:3)//'F'//r
     end associate
     do pass=1,3
        config=default_screen;config(3)=2*pass-1;config(5)=pass
        call surface(.false.,ok)
        if(.not.ok)error stop 'display'
        monitor%slot=merge(3,6,pass==2)
        if(pass==1)monitor%slot=1
        call fx_prepare(monitor,769,433,.false.,ok)
        if(.not.ok)error stop 'optics'
        call install_layout(board);call begin_tape
        if(memory_error)error stop 'machine allocation'
        probes=0;probes(1:3)=[5,9,17];probe_trace=0
        tape=0;fall_tape=0;history_bits=0
        do t=1,len(keys)
           m=index(alphabet,keys(t:t))-1
           slot_no=1+mod(head,rewind_slots)
           call advance(m,s)
           zoom=12*pass
           if(pass>1)then
              panx=(-1)**pass*(horizon-mod(471*t,4000000));pany=-panx
              if(mod(t,11)==0)then
                 previewing=.true.;scrollx=panx*16;scrolly=pany*16
                 call level
                 previewing=.false.;call level;call magnify
                 call fx_process(16666667_8*t)
              endif
           endif
           if(allocated(station%circuit))then
              bank=station%circuit
           else
              bank=0_8*bits
           endif
           observed=[int([regs,falling,elapsed,error_time,rewinding,death_count,head,available,rewind_slots,s,&
                station%id,station%state,station%drops,merge(1,0,interlock),volts,manual,wiring_map%motor,&
                terrain%value,tape(:,slot_no),fall_tape(:,slot_no),probe_trace(:,slot_no)],8),&
                bits,bank,history_bits(:,slot_no)]
           if(pass==1)then
              if(t==1)allocate(reference(size(observed),len(keys)))
              reference(:,t)=observed
           else
              if(any(reference(:,t)/=observed))error stop 'state, net or tape divergence'
              compared=compared+1
           endif
        enddo
        if(won/=1.or.tube/=1.or.station%id==0)error stop 'finish'
        if(pass==1)then
           final_ring=history_bits
        else
           if(any(final_ring/=history_bits))error stop 'full packed history'
        endif
     enddo
     deallocate(reference)
  enddo
  call fx_release
  print '(a,i0)','PASS expanded playback state comparisons ',compared
end program
