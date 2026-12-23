! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Measure transport work independently of the host audio queue and frame rate.
program measure_studio
  use operator_station
  implicit none
  integer(8) t0,t1,rate
  integer g,n,rep
  real audio(2,block_n)
  real(8) cosine,sine,ang,pi
  type(console_bus) racktest
  type(chip) patchtest
  real(8) folded(0:1)
  character(*),parameter :: path='music/canon/canon_per_3_violini_e_basso.mid'
  call at_root(files,'build/probe-profile');writing=.false.;call studio_start;call loadrm(1);call show_screen(title)
  call system_clock(count_rate=rate)
  call system_clock(t0);call midi_file(trim(path));call system_clock(t1)
  if(view/=smf_view.or.report_midi%issue/=''.or.end_tick/=14800)error stop 'Canon contact sheet'
  print *, 'Canon parse and sheet ms',1000d0*(t1-t0)/rate
  print *, 'Cues bytes',49*(storage_size(rehearsal)/8),' sheet bytes',2*size(contact_sheet)
  call action(2205);call action(2229);call music_back
  call system_clock(t0);call cue_to(end_tick-1)
  do while(seek_tick>=0)
     call preview_tick(audio)
  enddo
  call system_clock(t1)
  print *, 'Clear ms per tick',1000d0*(t1-t0)/rate/(end_tick-1)
  print *, 'Full seek ms',1000d0*(t1-t0)/rate
  call system_clock(t0);call cue_to(end_tick/2+89)
  do while(seek_tick>=0)
     call preview_tick(audio)
  enddo
  call system_clock(t1)
  print *, 'Warm seek ms',1000d0*(t1-t0)/rate
  call music_back
  ! A steady high drawbar note with vibrato, echo and detune off.
  ! Project the final second onto the frequency of its folded third partial.
  pi=acos(-1.d0)
  do rep=0,1
     call empty_bus(racktest)
     patchtest=standard_chip(g_voice,1,1);patchtest%id=3
     call set_patch(patchtest,1,122,0)
     call set_knob(patchtest,4,4)
     call set_knob(patchtest,6,0)
     call set_knob(patchtest,9,0)
     call set_knob(patchtest,10,0)
     call set_knob(patchtest,12,0)
     call set_knob(patchtest,15,31)
     if(rep==1)patchtest%initial=ibset(patchtest%initial,clear_bit)
     sine=0;cosine=0
     do n=1,120
        racktest%v%met=.false.;racktest%active=0
        call play_contacts(racktest,patchtest,1)
        call render_bus(racktest,audio)
        if(n<=60)cycle
        do g=1,block_n
           ang=2*pi*(48000.d0-3*midihz(122))*((n-1)*block_n+g)/48000
           sine=sine+sin(ang)*audio(1,g);cosine=cosine+cos(ang)*audio(1,g)
        enddo
     enddo
     folded(rep)=20*log10(max(1d-12,2*sqrt(sine**2+cosine**2)/48000))
     print *,'Folded third L dBFS',rep,folded(rep)
  enddo
  if(folded(0)<-80.or.folded(1)>folded(0)-25)error stop 'High drawbar partial'
end program
