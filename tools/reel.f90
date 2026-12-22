! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A short capture of actual controller runs. Fixed 60 Hz frames and
! corresponding 800-sample audio blocks are handed to ffmpeg for muxing.
program reel_capture
  use display, only: paint, pic
  use controller, only: writing, start, offset, records, held, left, right, space, hit, ke, ticks, &
       show_screen, title, step_game, sound
  implicit none
  integer,parameter :: order(4)=[1,3,5,12]
  integer :: which,j,k,i,q,n
  integer(kind=2) :: pcm(800)
  writing=.false.
  call loadrm(1)
  open(30,file='build/reel.bgr0',status='replace',access='stream',form='unformatted')
  open(31,file='build/reel.raw',status='replace',access='stream',form='unformatted')
  do i=1,167
     call capture
  enddo
  do which=1,size(order)
     n=order(which)
     call start(n)
     do j=offset(n),offset(n+1)-1
        q=mod(records(j),16)
        do k=1,records(j)/16
           held(left)=mod(q,4)==0; held(right)=mod(q,4)==2
           held(space)=btest(q,2); hit(ke)=btest(q,3)
           call capture
           if(which==4.and.ticks>=245) go to 100
        enddo
     enddo
     held=.false.
     do i=1,39
        call capture
     enddo
  enddo
100 held=.false.
  call show_screen(title)
  do i=1,120
     call capture
  enddo
  close(30); close(31)
contains
  subroutine capture
    call step_game
    call paint
    call synth(pcm,800,sound,0,0)
    write(30) pic
    write(31) pcm
  end subroutine
end program
