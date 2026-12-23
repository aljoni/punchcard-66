! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Only this interface knows SDL's C ABI. No wrappers or callbacks.
module sdl3
  use iso_c_binding
  implicit none
  type,bind(c) :: audio_spec
     integer(c_int) :: format, channels, freq
  end type
  integer,parameter :: key_down=int(z'300'),key_up=int(z'301'),focus_lost=int(z'20F'),close_request=int(z'210')
  type,bind(c) :: screen_mode
     integer(c_int) :: id,fmt,w,h
     real(c_float) :: density,hz
     integer(c_int) :: num_hz,den_hz
     type(c_ptr) :: internal
  end type
  interface
     function wrap_pixels(w,h,fmt,p,pitch) result(surface) bind(c,name="SDL_CreateSurfaceFrom")
       import
       integer(c_int), value :: w,h,fmt,pitch
       type(c_ptr), value :: p
       type(c_ptr) surface
     end function
     subroutine free_surface(surface) bind(c,name="SDL_DestroySurface")
       import
       type(c_ptr), value :: surface
     end subroutine
     function buffer_stream(buffer,n) result(io) bind(c,name="SDL_IOFromMem")
       import
       type(c_ptr), value :: buffer
       integer(c_size_t), value :: n
       type(c_ptr) io
     end function
     logical(c_bool) function save_png(surface,io,close) bind(c,name="SDL_SavePNG_IO")
       import
       type(c_ptr), value :: surface,io
       logical(c_bool), value :: close
     end function
     integer(c_int64_t) function position_io(io) bind(c,name="SDL_TellIO")
       import
       type(c_ptr), value :: io
     end function
     logical(c_bool) function close_io(io) bind(c,name="SDL_CloseIO")
       import
       type(c_ptr), value :: io
     end function
     integer(c_int) function display_for(w) bind(c,name='SDL_GetDisplayForWindow')
       import
       type(c_ptr),value :: w
     end function
     function desktop(id) result(p) bind(c,name='SDL_GetDesktopDisplayMode')
       import
       integer(c_int),value :: id
       type(c_ptr) p
     end function
     logical(c_bool) function closest(id,w,h,f,d,m) bind(c,name='SDL_GetClosestFullscreenDisplayMode')
       import
       integer(c_int),value :: id,w,h
       real(c_float),value :: f
       logical(c_bool),value :: d
       type(screen_mode) :: m
     end function
     logical(c_bool) function set_mode(w,p) bind(c,name='SDL_SetWindowFullscreenMode')
       import
       type(c_ptr),value :: w,p
     end function
     logical(c_bool) function pixels_in(w,x,y) bind(c,name='SDL_GetWindowSizeInPixels')
       import
       type(c_ptr),value :: w
       integer(c_int) :: x,y
     end function
     logical(c_bool) function points_in(w,x,y) bind(c,name='SDL_GetWindowSize')
       import
       type(c_ptr),value :: w
       integer(c_int) :: x,y
     end function
     function SDL_Init(arg0) result(value) bind(c,name="SDL_Init")
       import
       logical(c_bool) :: value
       integer(c_int), value :: arg0
     end function
     function SDL_InitSubSystem(arg0) result(value) bind(c,name="SDL_InitSubSystem")
       import
       logical(c_bool) :: value
       integer(c_int), value :: arg0
     end function
     function SDL_GetError() result(value) bind(c,name="SDL_GetError")
       import
       type(c_ptr) :: value
     end function
     function SDL_CreateWindow(arg0,arg1,arg2,arg3) result(value) bind(c,name="SDL_CreateWindow")
       import
       type(c_ptr) :: value
       character(kind=c_char) :: arg0(*)
       integer(c_int), value :: arg1
       integer(c_int), value :: arg2
       integer(c_int64_t), value :: arg3
     end function
     function SDL_SetWindowMinimumSize(arg0,arg1,arg2) result(value) bind(c,name="SDL_SetWindowMinimumSize")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       integer(c_int), value :: arg1
       integer(c_int), value :: arg2
     end function
     function SDL_SetWindowSize(arg0,arg1,arg2) result(value) bind(c,name="SDL_SetWindowSize")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       integer(c_int), value :: arg1
       integer(c_int), value :: arg2
     end function
     function SDL_SetWindowFullscreen(arg0,arg1) result(value) bind(c,name="SDL_SetWindowFullscreen")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       logical(c_bool), value :: arg1
     end function
     function SDL_CreateRenderer(arg0,arg1) result(value) bind(c,name="SDL_CreateRenderer")
       import
       type(c_ptr) :: value
       type(c_ptr), value :: arg0
       type(c_ptr), value :: arg1
     end function
     function SDL_CreateTexture(arg0,arg1,arg2,arg3,arg4) result(value) bind(c,name="SDL_CreateTexture")
       import
       type(c_ptr) :: value
       type(c_ptr), value :: arg0
       integer(c_int), value :: arg1
       integer(c_int), value :: arg2
       integer(c_int), value :: arg3
       integer(c_int), value :: arg4
     end function
     function SDL_SetTextureScaleMode(arg0,arg1) result(value) bind(c,name="SDL_SetTextureScaleMode")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       integer(c_int), value :: arg1
     end function
     function SDL_SetTextureBlendMode(arg0,arg1) result(value) bind(c,name="SDL_SetTextureBlendMode")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       integer(c_int), value :: arg1
     end function
     function SDL_SetRenderLogicalPresentation(arg0,arg1,arg2,arg3) result(value) bind(c,name="SDL_SetRenderLogicalPresentation")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       integer(c_int), value :: arg1
       integer(c_int), value :: arg2
       integer(c_int), value :: arg3
     end function
     function SDL_UpdateTexture(arg0,arg1,arg2,arg3) result(value) bind(c,name="SDL_UpdateTexture")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       type(c_ptr), value :: arg1
       type(c_ptr), value :: arg2
       integer(c_int), value :: arg3
     end function
     function SDL_RenderClear(arg0) result(value) bind(c,name="SDL_RenderClear")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
     end function
     function SDL_RenderTexture(arg0,arg1,arg2,arg3) result(value) bind(c,name="SDL_RenderTexture")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       type(c_ptr), value :: arg1
       type(c_ptr), value :: arg2
       type(c_ptr), value :: arg3
     end function
     function SDL_RenderPresent(arg0) result(value) bind(c,name="SDL_RenderPresent")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
     end function
     function SDL_PollEvent(arg0) result(value) bind(c,name="SDL_PollEvent")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
     end function
     function SDL_GetTicksNS() result(value) bind(c,name="SDL_GetTicksNS")
       import
       integer(c_int64_t) :: value
     end function
     subroutine SDL_DelayPrecise(arg0) bind(c,name="SDL_DelayPrecise")
       import
       integer(c_int64_t), value :: arg0
     end subroutine
     function SDL_OpenAudioDeviceStream(arg0,arg1,arg2,arg3) result(value) bind(c,name="SDL_OpenAudioDeviceStream")
       import
       type(c_ptr) :: value
       integer(c_int), value :: arg0
       type(c_ptr), value :: arg1
       type(c_funptr), value :: arg2
       type(c_ptr), value :: arg3
     end function
     function SDL_ResumeAudioStreamDevice(arg0) result(value) bind(c,name="SDL_ResumeAudioStreamDevice")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
     end function
     function SDL_CreateAudioStream(src,dst) result(value) bind(c,name="SDL_CreateAudioStream")
       import
       type(c_ptr),value :: src,dst
       type(c_ptr) :: value
     end function
     function SDL_GetAudioStreamData(stream,buf,n) result(value) bind(c,name="SDL_GetAudioStreamData")
       import
       type(c_ptr),value :: stream,buf
       integer(c_int),value :: n
       integer(c_int) :: value
     end function
     function SDL_GetAudioStreamQueued(arg0) result(value) bind(c,name="SDL_GetAudioStreamQueued")
       import
       integer(c_int) :: value
       type(c_ptr), value :: arg0
     end function
     function SDL_PutAudioStreamData(arg0,arg1,arg2) result(value) bind(c,name="SDL_PutAudioStreamData")
       import
       logical(c_bool) :: value
       type(c_ptr), value :: arg0
       type(c_ptr), value :: arg1
       integer(c_int), value :: arg2
     end function
     subroutine SDL_DestroyAudioStream(arg0) bind(c,name="SDL_DestroyAudioStream")
       import
       type(c_ptr), value :: arg0
     end subroutine
     subroutine SDL_DestroyTexture(arg0) bind(c,name="SDL_DestroyTexture")
       import
       type(c_ptr), value :: arg0
     end subroutine
     subroutine SDL_DestroyRenderer(arg0) bind(c,name="SDL_DestroyRenderer")
       import
       type(c_ptr), value :: arg0
     end subroutine
     subroutine SDL_DestroyWindow(arg0) bind(c,name="SDL_DestroyWindow")
       import
       type(c_ptr), value :: arg0
     end subroutine
     subroutine SDL_Quit() bind(c,name="SDL_Quit")
       import
     end subroutine
  end interface
contains
  ! The diagnostic loopback uses exactly the same format and queue limit
  ! as the device stream. Neither callback timing nor a device is needed.
  logical function queue_stereo(stream,pcm)
    type(c_ptr),intent(in) :: stream
    integer(c_int16_t),target,contiguous,intent(in) :: pcm(:,:)
    integer(c_int) queued,bytes
    bytes=size(pcm,kind=c_int)*int(c_sizeof(0_c_int16_t),c_int)
    queued=SDL_GetAudioStreamQueued(stream)
    queue_stereo=.false.
    if(queued>=0.and.queued<4*bytes)queue_stereo=SDL_PutAudioStreamData(stream,c_loc(pcm),bytes)
  end function
end module
