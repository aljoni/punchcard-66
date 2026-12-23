! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Run in an empty scratch directory. Capture only the actual workstation.
program desk_capture
  use operator_station
  implicit none
  integer j,t,film_unit,track_log
  integer(2) pcm(2,block_n)
  character(512) path,arg
  call get_command_argument(1,path);call get_command_argument(2,arg)
  if(exists('synthetic'))error stop 'Choose an empty folder'
  call at_root(files,'synthetic')
  if(.not.make_dir(files%data))error stop
  call studio_start;call loadrm(1);call show_screen(title)
  mute=0;clock60=0
  if(arg=='--compare')then
     call open_music
     do j=1,2
        assignments(1)=j;call start_score(1,j);call empty_bus(score_bus)
        call desk_enter;call action(2229)
        call output(track_log,'room'//num(j)//'.pcm')
        do t=1,merge(3600,14400,j==1)
           call music_tick(pcm,0)
           write(track_log)pcm
        enddo
        close(track_log)
        call music_back
     enddo
     stop
  endif
  import_source=title;call midi_file(trim(path))
  if(view/=smf_view)error stop 'provide an authorised MIDI file'
  call output(film_unit,'session.video');call output(track_log,'session.pcm')
  call action(2210)
  do t=1,merge(1120,6,arg=='--movie')
     if(t==150)call action(2201)
     if(t==248)call action(2202)
     if(t==370)call action(2205)
     if(t==466)call action(2229)
     if(t==560)call action(2255)
     if(t==690)call action(2255)
     if(t==785)call music_back
     if(t==786)call action(2200)
     if(t==821)call action(2215)
     if(t==926)call action(2216)
     if(t==927)call action(2217)
     clock60=t;call music_tick(pcm,0)
     write(track_log)pcm
     if(mod(t,2)==0)then
        call paint_station;write(film_unit)pic
     endif
     if(t==138)call photo('parts')
     if(t==172)call photo('voice')
     if(t==290)call photo('estimate')
     if(t==514)call photo('console')
     if(t==630)call photo('solo')
     if(t==990)call photo('loop')
  enddo
  close(film_unit);close(track_log)
  if(arg/='--movie')then
     call photo('parts');call action(2201);call photo('voice')
     call action(2202);call photo('estimate');call action(2205)
     call photo('console');call music_back
  endif
  call music_back;call open_music;call desk_enter
  do t=1,512
     call music_tick(pcm,0)
  enddo
  call photo('hall')
contains
  subroutine output(u,name)
    integer u
    character(*) name
    open(newunit=u,file=name,access='stream',form='unformatted',status='replace')
  end subroutine
  subroutine photo(name)
    character(*) name
    integer u
    call paint_station
    call output(u,name//'.frame');write(u)pic;close(u)
  end subroutine
end program
