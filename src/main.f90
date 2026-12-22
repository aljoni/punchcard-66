! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program punchcard
  use iso_c_binding
  use sdl3
  use display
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
  logical :: smoke
  integer :: key,pending,frames,queued,packets,steps
  character(40) :: arg
  call get_command_argument(1,arg)
  if(arg=='--version') then
     include 'version.inc'
     stop
  endif
  smoke=arg=='--smoke'.or.arg=='--smoke-portable'
  if(arg=='--smoke-portable') then
     call discover(files)
     if(.not.files%portable) error stop 'Missing portable flag'
     call read_profile(files,bests,bottles,mute)
     if(files%blocked) error stop 'Portable data unavailable'
     print '(a)', 'PASS portable path'
  endif
  writing=.not.smoke
  if(writing) call recover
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
           quit=.true.
        case(focus_lost)
           if(.not.smoke) call focus_pause
        case(key_down,key_up)
           key=words(7)
           if(key<1.or.key>511) cycle
           if(words(1)==key_down) then
              if(.not.held(key).and.ibits(words(10),8,8)==0) hit(key)=.true.
              held(key)=.true.
           else
              held(key)=.false.
           endif
        end select
     enddo
     if(hit(fkey).or.hit(68)) then
        full=.not.full
        ok=SDL_SetWindowFullscreen(window,full)
        if(.not.ok) full=.not.full
     endif
     now=SDL_GetTicksNS()
     due=max(due,now-4*step)
     do while(due<=now)
        if(smoke) call exercise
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
           pending=0
           ok=SDL_PutAudioStreamData(stream,c_loc(samples),1600)
           if(.not.ok) exit
           packets=packets+1; queued=queued+1600
        enddo
     endif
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
