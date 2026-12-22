! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program punchcard
  use iso_c_binding
  use sdl3
  use display
  use desktop_input
  use controller
  implicit none
  type(c_ptr) :: window,renderer,texture,stream
  type(audio_spec),target :: spec
  integer(c_int32_t),target :: pixels(0:511,0:287)
  integer(c_int64_t),target :: event(16)
  integer(c_int32_t) :: words(32)
  integer(c_int64_t),parameter :: step=16666667_c_int64_t
  integer(c_int64_t) :: due,now,started
  integer(c_int16_t),target :: samples(800)
  logical(c_bool) :: ok,full
  logical :: smoke,desk_smoke
  integer :: key,pending,frames,queued,packets,steps
  character(40) :: arg
  call configure_budget
  call get_command_argument(1,arg)
  if(arg=='--version') then
     include 'version.inc'
     stop
  endif
  desk_smoke=arg=='--designer-smoke'.or.arg=='--logic-smoke'
  smoke=desk_smoke.or.arg=='--smoke'.or.arg=='--smoke-portable'
  if(arg=='--smoke-portable'.or.arg=='--check-upgrade') then
     call discover(files)
     if(.not.files%portable) error stop 'Missing portable flag'
     call read_profile(files,bests,bottles,mute)
     if(files%blocked) error stop 'Portable data unavailable'
     print '(a)', 'PASS portable path'
     if(arg=='--check-upgrade') then
        if(any(bests<=0).or.any(bottles/=1).or.mute/=1) error stop 'old synthetic profile'
        call studio_start
        call read_index
        call preview_file
        if(.not.load_ok) error stop 'missing custom bay'
        if(verification(reader%bays(1))/=creator_bay) error stop 'custom creator proof'
        if(exists(join(root,'old.p66run'))) call check_legacy
        print '(a)','PASS upgrade, all campaign records, sound setting and custom bay'
        stop
     endif
  endif
  writing=.not.smoke
  if(writing) call recover
  if(writing) call studio_start
  call loadrm(1)
  call check(SDL_Init(32),'video')
  window=SDL_CreateWindow("PUNCHCARD '66"//c_null_char,1024,576,8224_c_int64_t)
  call check(logical(c_associated(window),kind=c_bool),'window')
  ok=SDL_SetWindowMinimumSize(window,512,288)
  renderer=SDL_CreateRenderer(window,c_null_ptr)
  call check(logical(c_associated(renderer),kind=c_bool),'renderer')
  call check(SDL_SetRenderLogicalPresentation(renderer,512,288,2),'letterbox')
  texture=SDL_CreateTexture(renderer,int(z'16362004'),1,512,288)
  call check(logical(c_associated(texture),kind=c_bool),'texture')
  call check(SDL_SetTextureScaleMode(texture,0),'nearest')
  call check(SDL_SetTextureBlendMode(texture,0),'opaque')
  stream=c_null_ptr
  if(SDL_InitSubSystem(16)) then
     spec=audio_spec(int(z'8010'),1,48000)
     stream=SDL_OpenAudioDeviceStream(-1,c_loc(spec),c_null_funptr,c_null_ptr)
     if(c_associated(stream)) then
        if(.not.SDL_ResumeAudioStreamDevice(stream)) then
           call SDL_DestroyAudioStream(stream)
           stream=c_null_ptr
        endif
     endif
  endif
  if(.not.c_associated(stream)) print '(a)','Audio output unavailable. Playing silently.'
  full=.false.; pending=0; frames=0; packets=0; steps=0
  started=SDL_GetTicksNS(); due=started
  do while(.not.quit)
     now=SDL_GetTicksNS()
     if(now<due) call SDL_DelayPrecise(due-now)
     do while(SDL_PollEvent(c_loc(event)))
        words=transfer(event,words)
        select case(words(1))
        case(256,close_request)
           call request_close
        case(1024:1027)
           call mouse_event(renderer,event)
        case(771)
           call receive_text(event(4))
        case(4096)
           call receive_drop(event(6))
        case(file_event)
           call dialog_event(event)
        case(focus_lost)
           if(.not.smoke) call focus_pause
        case(key_down,key_up)
           key=words(7)
           if(key<1.or.key>511) cycle
           if(words(1)==key_down) then
              if(.not.held(key).and.ibits(words(10),8,8)==0) hit(key)=.true.
              held(key)=.true.
              ! Snapshot modifiers on the event even for a very short chord.
              if(iand(words(9),int(z'0CC0'))/=0) hit(224)=.true.
              if(iand(words(9),3)/=0) hit(225)=.true.
           else
              held(key)=.false.
           endif
        end select
     enddo
     if((hit(fkey).or.hit(68)).and..not.typing.and.dialog==0) then
        full=.not.full
        ok=SDL_SetWindowFullscreen(window,full)
        if(.not.ok) full=.not.full
     endif
     now=SDL_GetTicksNS()
     due=max(due,now-4*step)
     do while(due<=now)
        if(desk_smoke) then
           call exercise_desk
        else if(smoke) then
           call exercise
        endif
        call step_game
        if(sound>0) pending=sound
        due=due+step
        steps=steps+1
     enddo
     ! Stream in bounded chunks, independent of the render rate.
     if(c_associated(stream)) then
        queued=SDL_GetAudioStreamQueued(stream)
        do while(queued>=0.and.queued<3200)
           call synth(samples,800,pending,mute,merge(1,0,view==paused))
           if(((view==running.and..not.freeze).or.(live.and..not.halt)).and.mute==0.and.dead==0) &
                call mix_tones(samples)
           pending=0
           ok=SDL_PutAudioStreamData(stream,c_loc(samples),1600)
           if(.not.ok) exit
           packets=packets+1; queued=queued+1600
        enddo
     endif
     call dialog_tick(window)
     call paint
     pixels=pic
     call check(SDL_UpdateTexture(texture,c_null_ptr,c_loc(pixels),2048),'upload')
     call check(SDL_RenderClear(renderer),'clear')
     call check(SDL_RenderTexture(renderer,texture,c_null_ptr,c_null_ptr),'copy')
     call check(SDL_RenderPresent(renderer),'present')
     frames=frames+1
  enddo
  if(smoke) then
     print '(a,i0,a,i0,a,f6.2,a,i0)', 'frames ',frames,'  ticks ',steps,'  fps ', &
          frames*1.d9/(SDL_GetTicksNS()-started),'  audio packets ',packets
  endif
  if(c_associated(stream)) call SDL_DestroyAudioStream(stream)
  call SDL_DestroyTexture(texture)
  call SDL_DestroyRenderer(renderer)
  call SDL_DestroyWindow(window)
  call SDL_Quit()
contains
  subroutine check(success,what)
    logical(c_bool) :: success
    character(*) what
    character(kind=c_char),pointer :: message(:)
    integer j
    if(success) return
    call c_f_pointer(SDL_GetError(),message,[1024])
    write(*,'(a)',advance='no') 'SDL '//what//' failed - '
    do j=1,1024
       if(message(j)==c_null_char) exit
       write(*,'(a)',advance='no') message(j)
    enddo
    error stop 1
  end subroutine
  subroutine check_legacy
    character(80) err
    logical bak
    call read_slot(2,reader,err,bak)
    if(err/=''.or.reader%n/=2.or..not.reader%collection.or.grid_on) error stop 'legacy campaign or grid'
    call unpack(load_text(join(root,'old.p66bay'),max_file),reader,.false.,err)
    if(err/='') error stop 'legacy bay'
    call unpack(load_text(join(root,'old.p66run'),max_file),reader,.false.,err)
    if(err/='') error stop 'legacy recording'
    print '(a)','PASS v1.1.0 saved campaign, bay, replay and grid'
  end subroutine
  subroutine exercise_desk
    select case(steps)
    case(8)
       call exercise_pointer(renderer,82,227)
    case(20)
       if(view/=studio_home) error stop 'missing desk'
       call exercise_pointer(renderer,110,78)
    case(35)
       if(view/=catalogue) error stop 'missing templates'
       call exercise_pointer(renderer,379,177)
    case(46)
       if(view/=workbench) error stop 'missing canvas'
       call check(SDL_SetWindowSize(window,512,288),'minimum size')
    case(67)
       call exercise_pointer(renderer,420,180)
    case(80)
       call exercise_pointer(renderer,254,196)
       if(count(marks)/=1) error stop 'minimum size selection'
       call check(SDL_SetWindowSize(window,915,661),'non-integral size')
    case(114)
       call exercise_pointer(renderer,454,229)
    case(130)
       if(.not.testing.or.view/=running) error stop 'letterboxed playtest'
       hit(62)=.true.
    case(148)
       if(view/=workbench.or.count(marks)/=1) error stop 'restore selection'
       call check(SDL_SetWindowSize(window,1024,576),'restore size')
    case(180)
       call exercise_pointer(renderer,418,60)
       if(tool/=1) error stop 'palette selection'
       print '(a)','PASS designer window, pointer, selection and playtest'
       if(arg=='--designer-smoke') then
          quit=.true.; return
       endif
       call check(SDL_SetWindowSize(window,915,661),'logic pointer scale')
       call action(1201)
    case(195)
       call exercise_pointer(renderer,456,54)
    case(201)
       if(group_no/=2) error stop 'logic drawer'
       call exercise_pointer(renderer,465,138)
    case(210)
       if(part_no/=g_not) error stop 'inverter'
       call exercise_pointer(renderer,110,124)
    case(219)
       call exercise_pointer(renderer,189,32)
    case(226)
       call exercise_pointer(renderer,114,124)
    case(232)
       call exercise_pointer(renderer,105,124)
    case(240)
       if(board%wiring%m/=1) error stop 'feedback lead'
       call exercise_pointer(renderer,455,232)
    case(255)
       if(.not.live) error stop 'workbench did not run'
       if(bits(1)/=mod(ticks,2)) error stop 'oscillator'
       print '(a)','PASS scaled Workbench placement, wiring and oscillator'
       quit=.true.
    end select
  end subroutine
  subroutine exercise
    select case(steps)
    case(40)
       hit(enter)=.true.
    case(50)
       hit(kh)=.true.
    case(140)
       call check(SDL_SetWindowSize(window,900,625),'resize')
    case(255)
       call check(SDL_SetWindowSize(window,1024,576),'resize back')
    case(332)
       if(replay_end==0.or.tube/=1.or.won/=1) error stop 'Playback failed'
    case(415)
       if(replay/=0.or.tube/=0.or.won/=0) error stop 'Restore failed'
       hit(esc)=.true.
    case(450)
       if(view/=paused) error stop 'Pause failed'
       quit=.true.
    end select
  end subroutine
end program
