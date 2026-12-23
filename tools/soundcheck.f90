! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! CPU-side benchmark, fixed input and output duration. No audio device.
program soundcheck
  use operator_station
  implicit none
  integer(8) a,b,rate
  integer j,i,lanes,n,pass,onsets,words(800)
  integer,parameter :: banks(6)=[1,4,32,64,128,256]
  integer(2) pcm(2,block_n)
  real(8) build_ms,cost_ms,peak_ms,tick_ms
  type(layout) stage
  type(volume) anthology,v
  type(console_bus) stress_bus
  real out(2,block_n)
  character(:),allocatable :: raw
  character(80) why
  logical good,clear_mix
  character(24) bench_option
  call get_command_argument(1,bench_option)
  clear_mix=bench_option=="--clear"
  call system_clock(count_rate=rate)
  writing=.false.;call loadrm(1);call show_screen(title)
  if(clear_mix)then
     call open_music;call desk_enter;call action(2229);call music_back;call music_back
  endif
  call music_tick(pcm,0);call system_clock(a)
  do i=1,3600
     call music_tick(pcm,0)
  enddo
  call system_clock(b)
  print '(a,f9.4)','Title mix ms/tick ',duration(a,b)/3600
  print '(a)','Readers | cards | bytes | build ms | mount ms | logic ms/tick | mix+logic ms/tick | peak ms | attacks'
  do pass=1,size(banks)
     lanes=banks(pass)
     call system_clock(a)
     call score_start(stage,'LIGHT AND SOUND',4,lanes)
     do j=1,lanes
        do i=1,size(words)
           words(i)=code_for(36+mod(i+j*7,48),71,i)
        enddo
        call punch_line(stage,j,words,6,2,60,16,.true.,.false.,'STRINGS')
        if(clear_mix)stage%wiring%c(j*3)%initial=ibset(stage%wiring%c(j*3)%initial,clear_bit)
     enddo
     anthology%bays(1)%plan=stage;raw=packed(anthology,'BAY')
     call system_clock(b);build_ms=duration(a,b)
     call system_clock(a)
     call unpack(raw,v,.false.,why)
     if(why/='')error stop why
     call mount(v%bays(1)%plan%wiring);call power_on
     call system_clock(b);cost_ms=duration(a,b)
     call system_clock(a)
     do i=1,3200
        call clock_board(0)
     enddo
     call system_clock(b);tick_ms=duration(a,b)/3200
     call empty_bus(stress_bus);n=240;peak_ms=0
     call system_clock(a)
     do i=1,n
        call roundtrip
     enddo
     call system_clock(b)
     print '(2i6,i10,5f11.4,i7)',lanes,10*lanes,len(raw),build_ms,cost_ms,tick_ms,duration(a,b)/n,peak_ms,stress_bus%starts
  enddo
  call surface(.true.,good)
  call music_copy(stage,title);call paint_station
  call system_clock(a)
  do i=1,120
     call paint_station
  enddo
  call system_clock(b)
  print '(a,f9.4)','Editor CPU ms/frame ',duration(a,b)/120
contains
  real(8) function duration(t1,t2)
    integer(8) t1,t2
    duration=1000.d0*(t2-t1)/rate
  end function
  subroutine roundtrip
    integer(8) t1,t2
    call system_clock(t1)
    call clock_board(0);call orchestra(stress_bus,out,.true.)
    call system_clock(t2);peak_ms=max(peak_ms,duration(t1,t2))
  end subroutine
end program
