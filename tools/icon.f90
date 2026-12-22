! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Assemble macOS ICNS chunks directly from the PNG sizes rendered by sips.
program icon
  implicit none
  character(4),parameter :: tag(10)=['icp4','ic11','icp5','ic12','ic07','ic13','ic08','ic14','ic09','ic10']
  character(3),parameter :: size(5)=['16 ','32 ','128','256','512']
  integer i,total,length
  character(:),allocatable :: png,filename,d
  open(20,file='build/Punchcard.icns',access='stream',form='unformatted',status='replace')
  write(20) 'icns',be(0)
  total=8
  do i=1,10
     d=trim(size((i+1)/2))
     filename='build/Punchcard.iconset/icon_'//d//'x'//d
     if(mod(i,2)==0) filename=filename//'@2x'
     open(21,file=filename//'.png',access='stream',form='unformatted',status='old')
     inquire(unit=21,size=length)
     allocate(character(length)::png)
     read(21) png
     close(21)
     write(20) tag(i),be(length+8),png
     deallocate(png)
     total=total+length+8
  enddo
  write(20,pos=5) be(total)
  close(20)
contains
  function be(n)
    integer :: n
    character(4) :: be
    be=char(ibits(n,24,8))//char(ibits(n,16,8))//char(ibits(n,8,8))//char(ibits(n,0,8))
  end function
end program
