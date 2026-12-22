! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program paper_tests
  use display
  implicit none
  type(bundle) a,b
  type(volume),save :: v,u
  character(:),allocatable :: data,s
  character(80) err
  integer i,j,k,t,n,checks,d,ev
  logical ok
  character(255) arg
  writing=.false.;root='';checks=0
  call get_command_argument(1,arg)
  if(arg=='--receive')then
     call get_command_argument(2,arg)
     call unpack(load_text(trim(arg),max_file),u,.false.,err)
     call verify(err==''.and.u%n==8,'foreign paper deck')
     print *,'PASS foreign paper programmes and recordings'
     stop
  endif
  a=blank_pack(card_form,1)
  do j=1,12
     do i=1,80
        call verify(holes(a,1,i)==2**(j-1)-1,'raw bits')
        call imprint(a,1,i,ibset(holes(a,1,i),j-1))
        call verify(holes(a,1,i)==2**j-1,'bit order')
     enddo
  enddo
  a=blank_pack(card_form,2048)
  do i=1,a%n
     call imprint(a,i,80,i)
  enddo
  s=wrapping(a)
  call verify(unwrap(s,b),'stock packet')
  call verify(b%raw==a%raw,'card image')
  do i=1,2048
     call verify(shift_one(a,b,.false.),'FIFO')
     call verify(holes(b,b%n,80)==i,'FIFO order')
  enddo
  do i=1,2048
     call verify(shift_one(b,a,.true.),'reverse transfer')
  enddo
  call verify(serial_stock(a)==serial_stock(b),'order restored')
  a=blank_pack(reels,max_roll)
  do i=1,256
     call imprint(a,1,i,i-1)
     call verify(holes(a,1,i)==i-1,'tape data')
  enddo
  call imprint(a,1,max_roll,129)
  s=wrapping(a)
  call verify(unwrap(s,b),'long reel')
  call verify(b%raw==a%raw,'exact reel')
  call verify(.not.unwrap(s(:len(s)-1),b),'truncated reel')
  s(60:60)='X'
  call verify(.not.unwrap(s,b),'corrupt reel')
  call verify(.not.read_stock('1'//repeat('0',52),b),'bad card length')
  call verify(.not.read_stock('4'//repeat('0',52),b),'bad type')
  call verify(.not.read_stock('2'//repeat('0',52),b),'control codes')
  associate(r=>v%bays(1)%plan%wiring)
    r%bench=.true.;r%wide=.true.
    call put_chip(r,g_reader,-1000000,6,2)
    call put_chip(r,g_punch,1000000,6,2)
    do i=1,12
       call connect(r,1,2,6+i,1,i)
    enddo
    do j=1,2
       a=blank_pack(card_form,2)
       if(j==1)then
          do i=1,80
             call imprint(a,1,i,mod(i*809,4096))
          enddo
          call imprint(a,2,80,4095)
       endif
       call seed_stock(r,j,1,a)
    enddo
    call verify(safe_patch(r,32),'media patch')
    call install_layout(v%bays(1)%plan);call begin_tape
    do i=1,324
       call advance(1,ev)
    enddo
    call verify(freight%bin(6)%n==2,'two copies')
    do j=1,2
       do i=1,80
          call verify(holes(freight%bin(6),j,i)==holes(r%stock(1)%parcel,j,i),'parallel copy')
       enddo
    enddo
    call back(324)
    call verify(freight%bin(3)%n+freight%bin(6)%n==0,'undo ejection')
    call verify(serial_stock(freight%bin(4))==r%stock(2)%parcel%raw,'undo all punches')
    call verify(serial_stock(freight%bin(1))==r%stock(1)%parcel%raw,'undo read')
    data=packed(v,'BAY')
    call unpack(data,u,.false.,err)
    if(err/='')print *,err
    call verify(err=='','read format four')
    call verify(packed(u,'BAY')==data,'lossless programme')
    data(9:11)='3 3'
    call unpack(data,u,.false.,err)
    call verify(err/='','legacy format refuses new machinery')
  end associate
  print '(a,i0)','PASS paper checks ',checks
contains
  subroutine verify(truth,why)
    logical truth
    character(*) why
    if(.not.truth)then
       print *,checks,why
       error stop 'paper regression'
    endif
    checks=checks+1
  end subroutine
end program
