! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Only this interface knows SDL's C ABI. No wrappers or callbacks.
module sdl3
  use iso_c_binding
  implicit none
  type,bind(c) :: audio_spec
     integer(c_int) :: format, channels, freq
  end type
  integer,parameter :: key_down=int(z'300'),key_up=int(z'301'),focus_lost=int(z'20F'),close_request=int(z'210')
  interface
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
end module
