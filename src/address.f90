! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! One key per occupied cell. Keep headroom for differences of two fixed-point
! positions, swept boxes and beam endpoints in the original INTEGER registers.
module address_space
  implicit none
  integer,parameter :: horizon=4000000, absent=-1040000000, max_parts=262144
  integer :: part_limit=65536
  type cell_map
     integer(8),allocatable :: address(:)
     integer,allocatable :: value(:)
     integer :: mask=0
  end type
  type(cell_map),save :: terrain,flags
  logical :: wide_world=.false.,has_unit=.true.,has_prize=.true.,rails=.false.
  integer :: edges(5)=[-horizon,-horizon,horizon,horizon,64]
contains
  elemental integer function cell_of(x)
    integer,intent(in)::x
    cell_of=(x-modulo(x,256))/256
  end function
  elemental logical function within(x,y)
    integer,intent(in)::x,y
    within=min(x,y)>=-horizon.and.max(x,y)<=horizon
  end function
  elemental integer(8) function address(x,y)
    integer,intent(in)::x,y
    address=ishft(int(y,8)+4194304,24)+int(x,8)+4194304
  end function
  logical function prepare(map,n)
    type(cell_map),intent(inout)::map
    integer n,k,stat
    prepare=.false.
    k=8
    do while(k<2*n)
       k=k*2
    enddo
    if(k/=map%mask+1)then
       map=cell_map()
       allocate(map%address(0:k-1),map%value(0:k-1),stat=stat)
       if(stat/=0)then
          map=cell_map(); return
       endif
       map%mask=k-1
    endif
    map%address=-1; map%value=0
    prepare=.true.
  end function
  ! Odd probe stride visits every slot in a power-of-two table.
  integer function position(map,key) result(i)
    type(cell_map),intent(in)::map
    integer(8) key,mix64
    integer step
    mix64=ieor(key,ishftc(key,29,53))
    mix64=ieor(mix64,shiftr(mix64,17))
    mix64=ieor(mix64,shiftl(mix64,13))
    mix64=ieor(mix64,shiftr(mix64,27))
    i=iand(int(ibits(mix64,0,30)),map%mask)
    step=ior(iand(int(ibits(mix64,19,30)),map%mask),1)
    do while(map%address(i)/=-1.and.map%address(i)/=key)
       i=iand(i+step,map%mask)
    enddo
  end function
  integer function query(map,x,y)
    type(cell_map),intent(in)::map
    integer x,y
    query=0
    if(map%mask>0)query=map%value(position(map,address(x,y)))
  end function
  subroutine assign_cell(map,x,y,v)
    type(cell_map)::map
    integer x,y,v,i
    integer(8) key
    key=address(x,y)
    i=position(map,key)
    map%address(i)=key; map%value(i)=v
  end subroutine
end module
