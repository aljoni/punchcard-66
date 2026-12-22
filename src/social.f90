! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A headless exposure. Enter before configuring any game or profile state.
module social_preview
  use iso_c_binding
  use iso_fortran_env, only: error_unit
  use sdl3, only: wrap_pixels,free_surface,buffer_stream,save_png,position_io,close_io
  use pc_files, only: store_text,exists
  use glass, only: pic,sw,sh,desk_pixels
  use monitors, only: monitor_card,custom_slot,dial_count,dial_min,dial_max,knobs
  use phosphor, only: fx_prepare,fx_process,fx_pixels,fx_release,fx_active,fx_history
  use cover, only: compose,scenes
  implicit none
  private
  public :: print_cover
  character(20),parameter :: presets(11)=[character(20)::'classic','soft-bloom','colour-crt', &
    'green-phosphor','amber-phosphor','vintage-lcd','early-colour-lcd','plasma','vfd','modern-lcd','box-art']
contains
  subroutine fail(message)
    character(*),intent(in) :: message
    write(error_unit,'(a)') 'Social preview: '//message
    stop 1, quiet=.true.
  end subroutine

  function argument(i) result(s)
    integer,intent(in) :: i
    character(:),allocatable :: s
    integer n,stat
    call get_command_argument(i,length=n,status=stat)
    if(stat/=0.or.n<1)call fail('An option or its value is missing. See --social-preview --help.')
    allocate(character(n)::s)
    call get_command_argument(i,s,status=stat)
    if(stat/=0)call fail('Could not read argument.')
  end function

  ! Some older compilers mishandle FINDLOC on padded character arrays.
  integer function lookup(names,s)
    character(*),intent(in) :: names(:),s
    integer i
    lookup=0
    do i=1,size(names)
       if(trim(names(i))==s)lookup=i
    enddo
  end function

  subroutine dial(s,settings)
    character(*),intent(in) :: s
    integer,intent(inout) :: settings(:)
    integer j,n,v
    j=index(s,'=')
    if(j<2.or.j>3.or.len(s)<=j.or.len(s)>j+2) call fail('Use --dial N=V with decimal numbers.')
    if(verify(s(:j-1)//s(j+1:),'0123456789')/=0)call fail('Use --dial N=V with decimal numbers.')
    read(s(:j-1),*) n
    read(s(j+1:),*) v
    if(n<1.or.n>=dial_count)call fail('Choose a Display Lab dial from 1 to 23.')
    if(v<dial_min(n).or.v>dial_max(n))call fail('Value outside the Display Lab range for '//s)
    settings(n)=v
  end subroutine

  subroutine print_cover
    character(:),allocatable :: file,key,value
    integer i,k,scene,width,settings(dial_count),n
    type(monitor_card) screen
    logical replace,ok
    integer,allocatable :: full(:,:)
    file='social-preview.png';scene=1;width=1280;screen%slot=custom_slot
    replace=.false.;settings=-1
    i=2
    do while(i<=command_argument_count())
       key=argument(i);i=i+1
       select case(key)
       case('--help')
          print '(a)', 'punchcard66 --social-preview [--output FILE.png] [--replace] [--width 1280|640|320]'
          print '(a)','Default: machine-room, box-art, 1280 x 640, social-preview.png'
          print '(a,*(1x,a))','--scene', (trim(scenes(k)),k=1,size(scenes))
          print '(a,*(1x,a))','--preset', (trim(presets(k)),k=1,size(presets))
          print '(a)','--dial N=V   Override a Display Lab control (1-23). Repeat to combine.'
          return
       case('--replace')
          replace=.true.
       case('--scene','--preset','--output','--width','--dial')
          value=argument(i);i=i+1
          if(index(value,'--')==1)call fail('Missing value for '//key)
          select case(key)
          case('--scene')
             scene=lookup(scenes,value)
             if(scene==0)call fail('Unknown scene '//value//'. See --social-preview --help.')
          case('--preset')
             screen%slot=lookup(presets,value)
             if(screen%slot==0)call fail('Unknown preset '//value//'. See --social-preview --help.')
          case('--output')
             file=value
          case('--dial')
             call dial(value,settings)
          case('--width')
             if(.not.any(value==[character(4)::'1280','640','320']))call fail('Width must be 1280, 640 or 320.')
             read(value,*)width
          end select
       case default
          call fail('Unknown option '//key//'. See --social-preview --help.')
       end select
    enddo
    n=len(file)
    if(n<=4)call fail('Choose a .png output file.')
    if(file(n-3:)/='.png'.and.file(n-3:)/='.PNG')call fail('Choose a .png output file.')
    if(.not.replace)then
       if(exists(file))call fail('File exists. Choose another name or add --replace.')
    endif
    if(screen%slot==custom_slot)then
       ! Box art starts at Soft Bloom. Retain a hint of the cabinet glass.
       screen%slot=2
       screen%own=knobs(screen)
       screen%own([2,7,13,18,22,23])=[6,5,2,3,1,3]
       screen%slot=custom_slot
    endif
    if(any(settings>=0))then
       screen%own=knobs(screen)
       where(settings>=0)screen%own=settings
       screen%slot=custom_slot
    endif

    ! The optical pass always runs at full print resolution. Temporal cards
    ! see the same final twelve 60 Hz exposures, even on a very slow host.
    sw=640;sh=320
    allocate(desk_pixels(0:sw-1,0:sh-1))
    pic=>desk_pixels
    call fx_prepare(screen,1280,640,.false.,ok)
    if(.not.ok)call fail('Cannot allocate the Display Lab surface.')
    do i=merge(1,12,fx_history>0),12
       call compose(scene,60+i)
       call fx_process(16666667_8*i)
    enddo
    if(fx_active)then
       call proof(fx_pixels,width,file,replace)
    else
       allocate(full(0:1279,0:639))
       do k=0,1
          do i=0,1
             full(i::2,k::2)=pic
          enddo
       enddo
       call proof(full,width,file,replace)
    endif
    call fx_release
    nullify(pic)
    deallocate(desk_pixels)
  end subroutine

  subroutine proof(rgb,width,file,replace)
    integer,contiguous,intent(in),target :: rgb(0:,0:)
    integer,intent(in) :: width
    character(*),intent(in) :: file
    logical,intent(in) :: replace
    integer,allocatable,target :: small(:,:)
    integer x,y,q,channel,v,c
    q=size(rgb,1)/width
    if(q==1)then
       call encode(rgb,file,replace)
       return
    endif
    ! A proof is the area average of each 2x2 or 4x4 block of finished glass.
    allocate(small(0:width-1,0:width/2-1))
    do y=0,width/2-1
       do x=0,width-1
          c=0
          do channel=0,16,8
             v=sum(ibits(rgb(x*q:x*q+q-1,y*q:y*q+q-1),channel,8))
             c=c+ishft((v+q*q/2)/(q*q),channel)
          enddo
          small(x,y)=c
       enddo
    enddo
    call encode(small,file,replace)
  end subroutine

  subroutine encode(rgb,file,replace)
    integer(c_int),contiguous,intent(in),target :: rgb(:,:)
    character(*),intent(in) :: file
    logical,intent(in) :: replace
    integer(c_int),parameter :: xrgb8888=int(z'16161804')
    type(c_ptr) image,stream
    character(kind=c_char,len=:),allocatable,target :: bytes
    integer(c_int64_t) n
    logical(c_bool) ok,closed
    ! Encode in memory, then use the same checked atomic write as game files.
    allocate(character(5*size(rgb)+65536)::bytes)
    image=wrap_pixels(size(rgb,1),size(rgb,2),xrgb8888,c_loc(rgb),4*size(rgb,1))
    if(.not.c_associated(image))call fail('Cannot prepare the image.')
    stream=buffer_stream(c_loc(bytes),len(bytes,kind=c_size_t))
    if(.not.c_associated(stream))call fail('Cannot prepare the PNG buffer.')
    ok=save_png(image,stream,.false._c_bool)
    n=position_io(stream)
    closed=close_io(stream)
    call free_surface(image)
    if(.not.ok.or..not.closed.or.n<1.or.n>len(bytes))call fail('PNG encoding failed.')
    if(.not.store_text(file,bytes(:n),replace))call fail('Cannot save '//file//'. Check directory and permissions.')
    print '(a,i0,a,i0,a,i0,a)',file//'  ',size(rgb,1),' x ',size(rgb,2),'  ',n,' bytes'
  end subroutine
end module
