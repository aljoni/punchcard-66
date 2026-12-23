! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! In an empty working directory, compare the console with an exported circuit.
program mixing
  use operator_station
  use, intrinsic :: ieee_arithmetic
  implicit none
  type(layout) rig
  type(volume) bundle_out,bundle_in
  type(console_bus) live_test
  type(chip) patch_test
  real reference(2,block_n),heard(2,block_n),cue_test(2,block_n)
  character(96) issue
  character(512) arg
  character(:),allocatable::raw,track_bytes
  integer assertions,j,i,k,logfile
  assertions=0
  call at_root(files,'synthetic')
  if(.not.make_dir(files%data))error stop 'test profile'
  call studio_start;call loadrm(1);call show_screen(title)
  call get_command_argument(1,arg)
  if(len_trim(arg)>0)then
     call unpack(load_text(trim(arg),max_file),bundle_in,.false.,issue)
     call check_this(issue=='','foreign mix')
     call check_this(packed(bundle_in,'BAY')==load_text(trim(arg),max_file),'canonical mix')
     call play_export
     print *,'PASS foreign mix playback';stop
  endif
  call timing_fixture
  ! Format 0. One channel changes instrument, a second plays drums. Hold
  ! the opening C with CC64 through a chord, then insert a quiet passage.
  track_bytes=bytes('00ff0305425241535300c02800b0407f00903c780099247030803c0000892400'//&
       '009040602080400010b0400000c0040090425000e001206080420000ff2f00')
  raw=bytes('4d546864000000060000000100604d54726b000000')//achar(len(track_bytes))//track_bytes
  call parse_smf(raw,draft_midi,issue)
  call check_this(issue==''.and.draft_midi%seats==3,'format zero split')
  call check_this(draft_midi%desk(1)%hits==2.and.draft_midi%desk(1)%low==60.and.draft_midi%desk(1)%high==64,'stats')
  call check_this(draft_midi%desk(2)%suggest==14.and.draft_midi%desk(3)%suggest==2,'kit and programme')
  call check_this(draft_midi%notes(1)%stop==500.and.draft_midi%bends==1,'pedal and bend')
  call show_screen(smf_view);music_section=1;import_choices=choices_music()
  call update_press(.true.);call paint_station
  call action(2204);call check_this(end_tick==0.and.report_midi%issue/='','empty')
  call action(2227);call check_this(report_midi%n==3,'enable channel 1')
  call action(2226);call check_this(report_midi%n==0,'disable track')
  call action(2203);call action(2235);call check_this(report_midi%n==3,'exclude kit')
  call action(2203);call action(2232);call action(2225)
  call check_this(draft_midi%desk(3)%offset==1,'local semitone')
  call action(2201);call paint_station;call action(2209)
  call check_this(knob(draft_midi%desk(3)%sound,1)==2,'preset')
  call action(2220);call action(2222)
  call action(2202);call paint_station
  call check_this(report_midi%cables==14*report_midi%lanes,'wire bill')
  call action(2205);call paint_station
  call point_mouse(52,151,1,1,1);call point_mouse(52,117,0,0,0);call point_mouse(52,117,1,-1,1)
  call check_this(knob(draft_midi%desk(1)%sound,7)==31.and.drag_slider==0,'mouse fader')
  call action(2254);call action(2265);call action(2246);call action(2229)
  call check_this(btest(draft_midi%desk(2)%sound%initial,solo_bit),'solo flag')
  call check_this(btest(draft_midi%desk(1)%sound%initial,mute_bit),'mute flag')
  call check_this(master_step(draft_midi%desk(3)%sound)==30,'master')
  call music_back;call action(2212);call preview_tick(heard)
  call check_this(rehearsal%active==1.and.rehearsal%v(1)%shape==8,'drum solo')
  call action(2211);call action(2205);call action(2248);call music_back
  call check_this(master_step(draft_midi%desk(2)%sound)==31,'reset')
  call compare_machine(2)
  call action(2211);call action(2112);call compare_machine(3)
  call action(2211);call action(2112);call action(2114);call compare_machine(1)
  call action(2211);call action(2218);call preview_tick(heard)
  call check_this(take_only==music_section.and.rehearsal%active==0,'single part audition')
  call action(2231);call action(2218)
  call check_this(take_only==0,'hear all after moving the cursor')
  call action(2218);call action(2103)
  call check_this(take_only==0.and.report_midi%n==3,'filter cancels hidden audition')
  call action(2203);call action(2211);call action(2210)
  do i=1,12
     call preview_tick(heard)
  enddo
  call action(2215);call preview_tick(cue_test)
  call action(2210);call preview_tick(heard)
  call check_this(all(heard==0.).and.at_tick==13,'pause')
  call action(2210);call preview_tick(heard);call action(2216);call action(2217)
  call preview_tick(heard)
  call check_this(at_tick==13.and.all(heard==cue_test),'exact loop including effects')
  call action(2217);call action(2211);call cue_to(12)
  do while(seek_tick>=0)
     call preview_tick(heard)
  enddo
  call action(2210);call preview_tick(heard)
  call check_this(all(heard==cue_test),'seek reconstructs envelopes')
  call paint_station
  call point_mouse(256,195,1,1,1);call point_mouse(256,195,1,-1,1)
  call check_this(max(at_tick,seek_tick)==(end_tick-1)/2,'timeline click')
  call action(2211);call music_back
  call check_this(.not.allocated(contact_sheet).and..not.allocated(cue_bank),'cancel frees memory')
  call midi_file('../../music/canon/canon_per_3_violini_e_basso.mid')
  call check_this(report_midi%n==1956,'real score')
  call check_this(import_choices%timing==clock_auto.and.import_choices%period==2,'automatic on import')
  call action(2202);call paint_station
  call point_mouse(140,117,1,1,1);call point_mouse(140,117,1,-1,1)
  call check_this(import_choices%timing==clock_economy.and.report_midi%collapsed>0,'economy pointer')
  call action(2124);call paint_station;call check_this(clock_details,'machine details')
  call action(2122);call check_this(import_choices%period==2.and..not.clock_details,'precision')
  call action(2123);call action(2109);call action(2120);call action(2123)
  call check_this(import_choices%period==6,'manual clock recalled')
  call action(2108);call check_this(end_tick==14800.and.import_choices%period==5,'manual compatibility')
  call action(2205);call action(2229);call action(2246);call action(2252);call action(2250);call action(2264)
  call music_back
  call compare_machine(1)
  raw=packed(bundle_in,'BAY')
  call check_this(index(raw,'P66 BAY 6 6')==1,'format six')
  call check_this(store_text('console.p66bay',raw,.false.),'save console')
  call play_export
  call music_back
  call open_music;call desk_enter;call action(2254);call action(2229);call action(2249);call confirm(.true.)
  call check_this(house_choice==0.and.btest(ensemble%c(3)%initial,mute_bit),'room persistence')
  call action(2009);chosen=.false.;chosen(3)=.true.;call action(2028);call action(2205);call action(2254)
  call check_this(.not.btest(board%wiring%c(3)%initial,mute_bit),'board mixer')
  call music_back;call music_back;call undo(-1)
  call check_this(btest(board%wiring%c(3)%initial,mute_bit),'board mix undo')
  call stress
  print '(a,i0)','PASS mixing checks ',assertions
contains
  subroutine check_this(good,label)
    logical good
    character(*) label
    if(.not.good)then
       print *,label,issue;error stop 'mixing'
    endif
    assertions=assertions+1
  end subroutine
  function bytes(s) result(b)
    character(*) s
    character(len(s)/2) b
    integer v,h
    do h=1,len(b)
       read(s(2*h-1:2*h),'(z2)')v
       b(h:h)=achar(v)
    enddo
  end function
  subroutine timing_fixture
    ! Synthetic edge train. No sound rendering, pitches or durations from a score.
    ! Two tracks, 480 PPQ. After the first quarter the interval changes
    ! from 250 to 187.5 ms. The latter spans 2.25 five-tick columns.
    type(transcription) trace
    type(choices_music) opt
    type(estimate) result
    integer(2),allocatable :: contacts(:,:)
    character(:),allocatable :: conductor,pulses
    character(96) why
    integer h,us,col,expected(66),observed(66)
    conductor=bytes('00ff510307a1208360ff510305b8d800ff2f00')
    pulses=bytes('00')//repeat(bytes('903c4001803c00816f'),66)//bytes('ff2f00')
    call parse_smf(bytes('4d546864000000060001000201e04d54726b000000')//achar(len(conductor))//conductor//&
         bytes('4d54726b0000')//achar(len(pulses)/256)//achar(mod(len(pulses),256))//pulses,trace,why)
    call check_this(why==''.and.trace%ppq==480.and.trace%tempos==2.and.trace%n==66,'two-track timing fixture')
    call check_this(trace%duration==12500.and.trace%notes(3)%at==500,'tempo boundary and final rest')
    do h=1,66
       us=min(h-1,2)*250000+max(0,h-3)*187500
       expected(h)=1+(60*us+2500000)/5000000
       observed(h)=abs(1000*trace%notes(h)%at-us)
    enddo
    call check_this(maxval(observed)<=500,'absolute PPQ times within half a millisecond')
    opt%period=5
    call compile_smf(trace,opt,result,columns=contacts)
    call check_this(result%issue==''.and.result%width==160.and.result%lanes==1,'whole cards include padding')
    call check_this(count(contacts/=0)==66,'one gate per timing pulse')
    observed=pack([(col,col=1,result%width)],contacts(1,:)/=0)
    call check_this(all(observed==expected),'no accumulated delta rounding on cards')
    opt%strip=.true.
    call compile_smf(trace,opt,result,columns=contacts)
    call check_this(result%issue==''.and.result%width==150.and.result%lanes==1,'tape has no card padding')
    call check_this(count(contacts/=0)==66.and.all(contacts(1,expected)/=0),'tape uses the same absolute grid')
    opt%timing=clock_auto
    call compile_smf(trace,opt,result,columns=contacts)
    call check_this(result%n==66.and.result%period==2.and.result%issue=='','variable tempo automatic')
    call check_this(result%worst_us<=16667.and.result%mean_us<10000,'tempo map error bound')
    opt%timing=clock_economy
    call compile_smf(trace,opt,result)
    call check_this(result%bytes<150.and.result%worst_us>16667,'economy explicitly trades timing for stock')

    ! Exact equal grids. Forty identical electrical pulses, 100 ms high
    ! and 100 ms low, make a single 80-column card at six ticks per step.
    pulses=bytes('00')//repeat(bytes('903c4060803c0060'),40)//bytes('ff2f00')
    call parse_smf(bytes('4d546864000000060000000101e04d54726b0000')//achar(len(pulses)/256)//&
         achar(mod(len(pulses),256))//pulses,trace,why)
    call check_this(why==''.and.trace%n==40,'uniform edge train')
    opt=choices_music(timing=clock_auto)
    call compile_smf(trace,opt,result,columns=contacts)
    call check_this(result%period==6.and.result%width==80.and.all(result%errors==0),'economical exact tie')
    call check_this(all(contacts(1,1:80:2)/=0).and.all(contacts(1,2:80:2)==0),'alternating contacts')
    opt%timing=clock_precision
    call compile_smf(trace,opt,result,columns=contacts)
    call check_this(result%period==2.and.result%width==240.and.all(result%errors==0),'finest exact tie')
    call check_this(result%width*result%period==480.and.count(contacts/=0)==120,'more paper preserves duration')
    opt%timing=clock_manual
    call compile_smf(trace,opt,result)
    call check_this(result%period==5.and.result%mean_us==20000.and.result%worst_us==33333,'manual five-tick error')
    opt%timing=clock_auto;opt%speed=200;opt%strip=.true.
    call compile_smf(trace,opt,result)
    call check_this(result%period==3.and.result%width==80.and.result%mean_us==0,'recompute after speed and tape')

    ! A long rest costs real paper. Size it without allocating a giant matrix.
    trace%stop_time=3600000000_8*trace%ppq;trace%duration=3600000
    trace%notes(:40)%rise=16000000;trace%notes(:40)%fall=32000000
    trace%notes(:40)%at=33;trace%notes(:40)%stop=67
    opt=choices_music(timing=clock_auto);trace%n=1
    call compile_smf(trace,opt,result)
    call check_this(result%period==2.and.result%width==108000.and.result%bytes==216000,'1350 cards for best timing')
    trace%n=40;opt%speed=25;opt%timing=clock_precision
    call compile_smf(trace,opt,result)
    call check_this(result%limited>0.and.result%period==8.and.result%bytes==8640000,'best feasible grid')
    opt%timing=clock_manual;opt%period=2
    call compile_smf(trace,opt,result,columns=contacts)
    call check_this(result%issue/=''.and..not.allocated(contacts),'over-budget manual request is not rescaled')
  end subroutine
  subroutine compare_machine(rounds)
    integer rounds,u,v
    type(estimate) measured
    call compile_smf(draft_midi,import_choices,measured,rig)
    call check_this(measured%issue=='','build '//measured%issue)
    call check_this(rig%wiring%m==measured%cables.and.rig%wiring%n==measured%devices,'exact estimate')
    bundle_out%bays(1)%plan=rig
    raw=packed(bundle_out,'BAY')
    call unpack(raw,bundle_in,.false.,issue)
    call check_this(issue=='','round trip')
    call check_this(raw==packed(bundle_in,'BAY'),'second export')
    call mount(bundle_in%bays(1)%plan%wiring);call power_on
    call empty_bus(live_test);call clear_cues;rolling=.true.
    do u=1,rounds*end_tick
       call preview_tick(heard);call orchestra(live_test,reference,.true.)
       if(any(reference/=heard))then
          print *,u,at_tick,report_midi%width,import_choices%strip
          print *,bits(3:rack%n:3),contact_sheet(:,1+(at_tick-1)/import_choices%period)
       endif
       call check_this(all(reference==heard),'preview versus live output')
       call check_this(rehearsal%starts==live_test%starts.and.rehearsal%over==live_test%over,'admission parity')
       call clock_board(0)
    enddo
  end subroutine
  subroutine play_export
    integer h
    call mount(bundle_in%bays(1)%plan%wiring);call power_on
    call empty_bus(live_test)
    open(newunit=logfile,file='console.events',access='stream',form='unformatted',status='replace')
    do h=1,14800
       call orchestra(live_test,heard,.true.)
       write(logfile)bits(:rack%n),live_test%starts,live_test%active
       call clock_board(0)
    enddo
    close(logfile)
    call check_this(live_test%starts>500,'audible export')
  end subroutine
  subroutine stress
    integer n,l
    real orig,clean
    do n=0,1
       call empty_bus(live_test)
       patch_test=standard_chip(g_voice,1,1)
       call set_patch(patch_test,5,60,0)
       if(n==1)patch_test%initial=ibset(patch_test%initial,clear_bit)
       do l=1,12
          patch_test%id=l;call play_contacts(live_test,patch_test,4095)
       enddo
       call render_bus(live_test,heard)
       call check_this(live_test%active==128.and.live_test%over==16,'dense budget')
       call check_this(all(ieee_is_finite(heard)).and.live_test%clip_hold>0,'finite and peak')
       if(n==0)orig=maxval(abs(heard))
       if(n==1)clean=maxval(abs(heard))
    enddo
    call check_this(clean<.881.and.clean<orig,'headroom')
    print *,'DENSE PEAK VINTAGE / CLEAR',orig,clean
  end subroutine
end program
