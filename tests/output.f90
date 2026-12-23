! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Read back complete packets from SDL, after game effects and limiting.
! A device-free stream has no asynchronous consumer and no format conversion.
program output_check
  use operator_station
  use iso_c_binding
  use sdl3,only: audio_spec,SDL_CreateAudioStream,SDL_GetAudioStreamData,SDL_DestroyAudioStream,queue_stereo
  implicit none
  type(audio_spec),target :: spec
  type(c_ptr) stream
  integer(c_int16_t),target :: received(2,block_n)
  integer(2),allocatable :: heard(:,:,:)
  integer compared,checks,j,clock_case
  character(:),allocatable :: settings
  call at_root(files,'synthetic')
  if(.not.make_dir(files%data))error stop 'test profile'
  writing=.true.;call studio_start;call loadrm(1);call show_screen(title)
  mute=0;levels=[62,90,86];checks=0;compared=0
  spec=audio_spec(int(z'8010'),2,48000)
  stream=SDL_CreateAudioStream(c_loc(spec),c_loc(spec))
  if(.not.c_associated(stream))error stop 'SDL audio loopback'
  call keep_music
  settings=load_text(join(root,'music.cfg'),48)
  call check(len(settings)==28.and.index(settings,'H17 ')==1,'legacy settings')
  call load_music_settings
  call check(.not.reader_fx.and.all(levels==[62,90,86]),'legacy default')
  ! Include multiple column-80 exchanges and a real editor autosave.
  do clock_case=1,2
     call compare(.false.,.false.,0,2050)
     call compare(.true., .true., 1,850)
     call compare(.false.,.true., 2,2050)
     call compare(.true., .false.,2,850)
  enddo
  ! Opt in to the old mechanical effects while all musical strips stay muted.
  call action(sim_edit);call open_music;call action(2003);call action(2037)
  reader_fx=.false.;call load_music_settings
  call check(reader_fx.and.all(levels==[62,90,86]),'reader preference')
  call music_back;call run_panel
  call pulse(17)
  call action(sim_edit);call open_music;call action(2003);call action(2037)
  call check(.not.reader_fx.and.load_text(join(root,'music.cfg'),48)==settings,'restore settings')
  call music_back
  ! Unwire only the first reader from its rack. Its click must survive
  ! simultaneous steps on the three later, silent musical readers.
  call disconnect_first
  call run_panel
  call check(.not.wiring_map%music_head(2).and.wiring_map%music_head(5),'independent reader routing')
  call pulse(17)
  ! A regular gameplay effect still makes it through the same final mixer.
  call action(sim_edit);call show_screen(title);call loadrm(1);call show_screen(running)
  levels(1)=0
  do j=1,300
     call packet(0)
  enddo
  call check(all(received==0),'quiet before jump')
  call packet(1)
  call check(any(received/=0),'gameplay jump effect')
  call SDL_DestroyAudioStream(stream)
  print '(a,i0,a,i0,a)','PASS SDL output / ',checks,' checks / ',compared,' stereo packets'
contains
  subroutine check(ok,reason)
    logical ok
    character(*) reason
    if(.not.ok)error stop reason
    checks=checks+1
  end subroutine
  subroutine packet(pending)
    integer pending,bytes
    integer(c_int16_t),target :: pcm(2,block_n)
    call music_tick(pcm,pending)
    if(.not.queue_stereo(stream,pcm))error stop 'SDL queue rejected packet'
    bytes=int(c_sizeof(received),c_int)
    if(SDL_GetAudioStreamData(stream,c_loc(received),bytes)/=bytes)error stop 'SDL short packet'
    if(any(pcm/=received))error stop 'SDL format or transfer'
  end subroutine
  subroutine compare(tape,clear,silence,duration)
    logical tape,clear
    integer silence,duration,i,k,pass,heads
    logical playing
    if(live)call action(sim_edit)
    call clear_recovery;call blank_job;call show_screen(title)
    import_source=title
    call midi_file('../../music/canon/canon_per_3_violini_e_basso.mid')
    call check(view==smf_view.and.report_midi%lanes==4,'load Canon')
    if(clock_case==1)call action(2123)
    if(tape)call action(2112)
    call check(import_choices%period==merge(5,2,clock_case==1),'manual and automatic grid')
    if(clear)then
       call action(2205);call action(2229);call music_back
    endif
    if(silence==1)call action(2238)
    if(silence==2)then
       do i=2238,2241
          call action(i)
       enddo
    endif
    allocate(heard(2,block_n,duration))
    do pass=1,2
       if(pass==2)then
          call action(2116)
          call check(view==workbench.and..not.live,'build board')
       endif
       ! Let the UI confirmation finish and the Workbench room start.
       do i=1,97
          call step_game;call packet(sound)
       enddo
       if(pass==2)call check(any(received/=0),'room was audible before F5')
       hit(merge(space,62,pass==1))=.true.
       playing=.false.;heads=0
       do k=1,duration
          call step_game;call packet(sound)
          if(k==1)then
             if(pass==1)call check(rolling.and.at_tick==1,'Space preview')
             if(pass==2)call check(live.and.ticks==0,'F5 live')
          endif
          if(pass==1)then
             heard(:,:,k)=received
          else
             if(noise>=15.and.noise<=18)heads=heads+1
             if(any(received/=heard(:,:,k)))then
                print *, 'SDL mismatch at packet',k,' event',sound,' CPU',noise,' tape',tape,' mute',silence
                error stop 'preview and live final mix differ'
             endif
             compared=compared+1
          endif
          playing=playing.or.any(received/=0)
       enddo
       call check(playing.eqv.(silence/=2),'muted parts and sounding parts')
       if(pass==2)then
          call check(heads>40,'physical readers really advanced')
          if(duration>1800)call check(exists(path_for(0)),'silent autosave retained')
       endif
    enddo
    deallocate(heard)
  end subroutine
  subroutine pulse(event)
    integer event,i
    do i=1,60
       call step_game;call packet(sound)
       if(sound==event.and.any(received/=0))exit
    enddo
    call check(i<=60,'audible mechanical step')
  end subroutine
  subroutine disconnect_first
    integer i,n
    associate(r=>board%wiring)
      n=0
      do i=1,r%m
         if(r%l(i)%src==r%c(2)%id.and.r%l(i)%dst==r%c(3)%id)cycle
         n=n+1;r%l(n)=r%l(i)
      enddo
      r%m=n
    end associate
  end subroutine
end program
