! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Audition only the finished contact sheet. Imported music has one synchronous
! clock and one straight-through reader per rack. No MIDI events reach a voice.
  subroutine clear_cues
    cue_at=-1;cue_at(0)=0
    if(allocated(cue_bank))deallocate(cue_bank)
    call empty_bus(rehearsal)
    at_tick=0;seek_tick=-1
  end subroutine
  subroutine close_press
    call clear_cues
    if(allocated(contact_sheet))deallocate(contact_sheet)
    rolling=.false.;punch_loop=.false.;mix_visible=.false.;take_only=0
    draft_midi=transcription()
  end subroutine
  subroutine update_press(reset_region)
    logical reset_region
    integer here
    here=max(at_tick,seek_tick)
    warning_key=0
    call compile_smf(draft_midi,import_choices,report_midi,columns=contact_sheet)
    if(report_midi%issue=='')import_choices%period=report_midi%period
    if(take_only>0.and..not.any(report_midi%seat(:report_midi%lanes)==take_only))take_only=0
    end_tick=0
    if(report_midi%issue=='')end_tick=report_midi%width*import_choices%period
    if(reset_region.or.mark_out==0.or.mark_out>end_tick)then
       mark_in=0;mark_out=end_tick;punch_loop=.false.
    endif
    call clear_cues
    if(end_tick==0)then
       rolling=.false.;return
    endif
    if(here>0)call cue_to(min(here,end_tick-1))
  end subroutine
  subroutine remember_console
    integer step_no,cell_no,istat
    if(at_tick==0)return
    if(.not.allocated(cue_bank))then
       allocate(cue_bank(49),stat=istat)
       if(istat/=0)return
    endif
    if(at_tick==mark_in.and.mark_in>0)then
       cell_no=49
    else
       step_no=max(60,(end_tick+47)/48)
       if(at_tick==0.or.mod(at_tick,step_no)/=0)return
       cell_no=at_tick/step_no
    endif
    if(cue_at(cell_no)/=at_tick)then
       cue_bank(cell_no)=rehearsal;cue_at(cell_no)=at_tick
    endif
  end subroutine
  subroutine cue_to(requested)
    integer requested,t,i
    if(end_tick==0)return
    t=max(0,min(end_tick-1,requested))
    if(punch_loop)t=min(mark_out-1,max(mark_in,t))
    i=maxloc(cue_at,dim=1,mask=cue_at<=t)-1
    if(at_tick>t.or.cue_at(i)>at_tick)then
       if(i==0)then
          call empty_bus(rehearsal)
       else
          rehearsal=cue_bank(i)
       endif
       at_tick=cue_at(i)
    endif
    seek_tick=merge(t,-1,t/=at_tick)
  end subroutine
  subroutine contact_tick(buf)
    real buf(2,block_n)
    integer j,col,m
    logical isolated
    type(chip) p
    call remember_console
    col=1+at_tick/import_choices%period
    rehearsal%v%met=.false.;rehearsal%active=0;rehearsal%over=0
    isolated=.false.
    do j=1,report_midi%lanes
       m=report_midi%seat(j)
       if(btest(draft_midi%desk(m)%sound%initial,solo_bit))isolated=.true.
    enddo
    do j=1,report_midi%lanes
       m=report_midi%seat(j)
       p=lane_chip(draft_midi,import_choices,report_midi,j)
       if(take_only>0)then
          if(take_only/=m)cycle
       else
          if(btest(p%initial,mute_bit))cycle
          if(isolated.and..not.btest(p%initial,solo_bit))cycle
       endif
       call play_contacts(rehearsal,p,int(contact_sheet(j,col)))
    enddo
    call render_bus(rehearsal,buf)
    at_tick=at_tick+1
  end subroutine
  subroutine preview_tick(buf)
    real buf(2,block_n)
    integer(8) t0,t1,hz
    integer i
    buf=0
    if(end_tick==0)return
    if(seek_tick>=0)then
       call system_clock(t0,hz)
       do i=1,128
          if(at_tick>=seek_tick)exit
          call contact_tick(buf)
          call system_clock(t1)
          if(t1-t0>hz/180)exit
       enddo
       if(at_tick>=seek_tick)seek_tick=-1
       buf=0
       return
    endif
    if(.not.rolling)return
    if(punch_loop.and.at_tick>=mark_out)call cue_to(mark_in)
    if(seek_tick>=0)return
    if(at_tick==end_tick)then
       if(import_choices%cycle)then
          at_tick=0
       else
          rolling=.false.;return
       endif
    endif
    call contact_tick(buf)
  end subroutine
  integer function strip_count()
    strip_count=0
    if(view==smf_view)then
       strip_count=draft_midi%seats
    else if(view==music_hall)then
       if(allocated(orchestration%instruments))strip_count=size(orchestration%instruments)
    else if(allocated(mix_racks))then
       strip_count=size(mix_racks)
    endif
  end function
  function strip_read(j) result(p)
    integer j
    type(chip) p
    if(view==smf_view)then
       p=draft_midi%desk(j)%sound
    else if(view==music_hall)then
       p=ensemble%c(orchestration%instruments(j))
    else
       p=board%wiring%c(mix_racks(j))
    endif
  end function
  subroutine strip_write(j,p)
    integer j,i
    type(chip) p
    if(view==smf_view)then
       draft_midi%desk(j)%sound=p
       cue_at(1:)=-1
       warning_key=0
    else if(view==music_hall)then
       i=orchestration%instruments(j)
       score%wiring%c(i)=p;ensemble%c(i)=p
    else
       board%wiring%c(mix_racks(j))=p
       voice_edit=board%wiring%c(music_chip)
    endif
  end subroutine
  real function strip_peak(j) result(a)
    integer j,k
    type(chip) p
    a=0
    if(view==smf_view)then
       if(.not.rolling.or.seek_tick>=0)return
       do k=1,size(rehearsal%v)
          associate(v=>rehearsal%v(k))
            if(v%slot<3.or.v%slot>report_midi%lanes*3)cycle
            if(report_midi%seat(v%slot/3)==j)a=max(a,v%level)
          end associate
       enddo
    else if(view==music_hall)then
       p=strip_read(j)
       a=max(0.,maxval(score_bus%v%level,mask=score_bus%v%slot==p%id))
    endif
  end function
  function reel_time(ticks) result(t)
    integer ticks,s
    character(10) t
    s=ticks/60
    write(t,'(i3,":",i2.2,".",i2.2)')s/60,mod(s,60),mod(ticks,60)*100/60
    t=adjustl(t)
  end function
