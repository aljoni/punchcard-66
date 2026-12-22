! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Review with an isolated profile. Raw interleaved s16 stereo and BGR0 frames.
program concert
  use operator_station
  implicit none
  character(512) example_file
  integer i,j,id,frame,video,audio_log,lim,track_unit
  integer(2) pcm(2,block_n)
  type(layout) copy
  call get_command_argument(1,example_file)
  if(exists('synthetic'))error stop 'Run from an empty directory'
  call at_root(files,'synthetic')
  if(.not.make_dir(files%data))error stop
  call studio_start;call loadrm(1);call show_screen(title)
  mute=0;clock60=240;call photo('title')
  call open_music
  do id=1,8
     if(id==6.or.id==7)cycle
     assignments(1)=id;call start_score(1,id);call empty_bus(score_bus)
     lim=660
     if(id==1)lim=3600
     if(id==2)lim=14400
     hall_page=1
     call output(audio_log,'room'//num(id)//'.pcm')
     call output(track_unit,'room'//num(id)//'.events')
     if(id==8)call output(video,'garden.video')
     do frame=1,lim
        clock60=frame
        if(id==8.and.frame==241)then
           hall_page=4;visitor=2
        endif
        if(id==8.and.frame==421)visitor=5
        if(id==2.and.frame==1000)desk_row=1
        call music_tick(pcm,0)
        write(audio_log)pcm
        write(track_unit)stage_bits(:ensemble%n),score_bus%starts,score_bus%active
        if(frame==181.or.(id==2.and.frame==2201))call photo('room'//num(id))
        if(id==8.and.mod(frame,2)==0)then
           call paint_station;write(video)pic
           if(frame==306)call photo('walk')
           if(frame==488)call photo('lights')
        endif
     enddo
     if(id==2)then
        hall_page=3;call photo('meters')
        hall_page=2;call photo('assign')
        hall_page=6;call photo('credits')
     endif
     close(audio_log);close(track_unit)
     if(id==8)close(video)
     print *,id,score_bus%starts,score_bus%active,position_of(stage_bits(2))
  enddo
  do i=2,5
     hall_page=i;call photo('page'//num(i))
  enddo
  import_source=music_hall
  call midi_file(trim(example_file))
  if(view/=smf_view)error stop 'provide Canon .mid path'
  call photo('midi');call action(2117);call photo('sound')
  call music_back;call music_back
  call start_score(1,3);assignments(1)=3;hall_page=1
  call output(audio_log,'changes.pcm')
  call output(video,'changes.video')
  do j=1,4
     call start_score(1,3)
     select case(j)
     case(2)
        do i=1,80,2
           call imprint(folios%bin(5),1,i,128)
        enddo
     case(3)
        ensemble%c(1)%arg=5
     case(4)
        call enter_bus
        copy=score
        copy%wiring%l(2)=copy%wiring%l(copy%wiring%m)
        copy%wiring%m=copy%wiring%m-1
        call mount(copy%wiring);call power_on
        call leave_bus
     end select
     do i=1,240
        clock60=clock60+1;call music_tick(pcm,0)
        write(audio_log)pcm
        if(mod(i,2)==0)then
           call paint_station;write(video)pic
        endif
     enddo
  enddo
  close(video);close(audio_log)
  call music_copy(score,title);call photo('bench')
  call action(run_test)
  do i=1,42
     clock60=clock60+1;call run_logic;call music_tick(pcm,0)
  enddo
  call photo('live')
  call action(sim_edit)
  music_chip=3;voice_edit=board%wiring%c(3);call show_screen(studio_mix)
  call output(audio_log,'presets.pcm')
  call output(video,'presets.video')
  do i=1,instrument_count
     call set_patch(voice_edit,i,merge(36,60,i==12.or.i==13),0)
     do j=1,120
        if(mod(j,30)==1)call audition_note(1+mod((j/30)*4,11))
        if(mod(j,30)==21)audition=0
        call music_tick(pcm,0)
        write(audio_log)pcm
        if(mod(j,2)==0)then
           call paint_station;write(video)pic
        endif
     enddo
  enddo
  close(video);close(audio_log)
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
