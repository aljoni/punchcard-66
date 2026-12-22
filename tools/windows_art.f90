! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Native 24-bit wizard bitmaps and multi-resolution ICO made with the
! same logo, robot, cabinet, and palette as the title screen.
program windows_art
  use display
  use iso_fortran_env, only: int16, int32
  implicit none
  integer i,j,k,n,x,y,c,off,sz
  integer,parameter :: sizes(6)=[16,24,32,48,64,128]
  integer :: small(139,71),art(0:127,0:127)
  character(:),allocatable :: png
  call loadrm(1)
  clock60=73
  call racks(clock60,1)
  call logo(8,4)
  do j=1,71
     do i=1,139
        x=8+2*(i-1); y=4+2*(j-1)
        small(i,j)=mix(mix(pic(x,y),pic(x+1,y),128),mix(pic(x,y+1),pic(x+1,y+1),128),128)
     enddo
  enddo
  call racks(clock60,1)
  call console(clock60)
  pic(0:163,77:287)=pic(325:488,26:236)
  call box(0,0,164,87,ink)
  pic(12:150,8:78)=small
  call box(0,85,164,2,orange)
  call box(0,287,164,1,orange)
  call bitmap('build/welcome.bmp',164,314)
  pic=deep
  call box(0,0,150,3,orange)
  call box(0,54,150,3,orange)
  call reel(121,28,21,55,1,paper,sand,brown)
  call stamp(9,10,'PUNCH',2,milk)
  call stamp(9,28,'CARD',2,milk)
  call stamp(57,28,"'66",2,peach)
  call leds(9,47,16,19,mint)
  call bitmap('build/header.bmp',150,57)
  pic=deep
  call panel_box(2,2,124,124,milk,paper,sand)
  call panel_box(7,7,114,114,steelc,slate,ink)
  call box(10,10,108,12,orange)
  do i=0,13
     call box(13+i*7,12,4,7,ink)
  enddo
  call glow(64,73,52,teal,155)
  call bot(64,119,4,1,0,0,mint)
  call glint(108,42,6,lemon)
  call glint(18,78,3,milk)
  art=pic(0:127,0:127)
  open(10,file='packaging/punchcard66.png',access='stream',form='unformatted',status='old')
  inquire(unit=10,size=sz)
  allocate(character(sz)::png)
  read(10) png
  close(10)
  open(10,file='build/Punchcard.ico',access='stream',form='unformatted',status='replace')
  write(10) 0_int16,1_int16,7_int16
  off=6+7*16
  do i=1,6
     n=sizes(i)
     k=40+4*n*n+4*n*((n+31)/32)
     write(10) char(n),char(n),0_int16,1_int16,32_int16,k,off
     off=off+k
  enddo
  write(10) 0_int32,1_int16,32_int16,sz,off
  do i=1,6
     n=sizes(i)
     write(10) 40,n,2*n,1_int16,32_int16,0,4*n*n,0,0,0,0
     do y=n-1,0,-1
        do x=0,n-1
           c=art((2*x+1)*64/n,(2*y+1)*64/n)
           write(10) ior(c,int(z'ff000000'))
        enddo
     enddo
     write(10) (0,j=1,n*((n+31)/32))
  enddo
  write(10) png
  close(10)
contains
  subroutine bitmap(file,w,h)
    character(*) file
    integer w,h,a,b,bytes,pad,color
    pad=modulo(-3*w,4)
    bytes=(w*3+pad)*h
    open(11,file=file,access='stream',form='unformatted',status='replace')
    write(11) 'BM',54+bytes,0,54,40,w,h,1_int16,24_int16,0,bytes,3780,3780,0,0
    do b=h-1,0,-1
       do a=0,w-1
          if(b>=288) then
             color=ink
             if(b>=299.and.b<=304.and.mod(a,9)<4.and.a>=10.and.a<154) color=paper
          else
             color=pic(a,b)
          endif
          write(11) char(ibits(color,0,8)),char(ibits(color,8,8)),char(ibits(color,16,8))
       enddo
       write(11) repeat(char(0),pad)
    enddo
    close(11)
  end subroutine
end program
