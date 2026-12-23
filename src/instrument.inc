! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  elemental logical function transport(k)
    integer,intent(in)::k
    transport=k>=g_reader.and.k<=g_coil
  end function
  logical function has_sound(r)
    type(patch),intent(in)::r
    has_sound=.false.
    if(r%n>0)has_sound=any(r%c(:r%n)%k==g_voice.or.&
        ((r%c(:r%n)%k==g_reader.or.r%c(:r%n)%k==g_tread).and.r%c(:r%n)%duty>1))
  end function
  ! Upper register bits travel with the rack, including clipboard and undo.
  elemental integer function master_step(p)
    type(chip),intent(in)::p
    master_step=31-ibits(p%initial,23,5)
  end function
  subroutine set_master(p,v)
    type(chip) p
    integer v
    call mvbits(31-max(0,min(31,v)),0,5,p%initial,23)
  end subroutine
  subroutine recall_patch(p,model)
    type(chip) p
    integer model,old,k,r,d
    old=p%initial;k=knob(p,8);r=knob(p,2);d=knob(p,3)
    call set_patch(p,model,r,d)
    call set_knob(p,8,k)
    p%initial=ior(p%initial,iand(old,not(patch_mask)))
  end subroutine
  integer function knob(p,j)
    type(chip),intent(in)::p
    integer j,d
    d=p%arg-1
    if(j>6)d=p%duty-1
    if(j>12)d=p%initial
    knob=ibits(d,knob_offset(j),knob_width(j))
  end function
  subroutine set_knob(p,j,v)
    type(chip)::p
    integer j,v,d
    d=max(0,min(knob_top(j),v))
    if(j<=6)then
       p%arg=p%arg-1
       call mvbits(d,0,knob_width(j),p%arg,knob_offset(j));p%arg=p%arg+1
    else if(j<=12)then
       p%duty=p%duty-1
       call mvbits(d,0,knob_width(j),p%duty,knob_offset(j));p%duty=p%duty+1
    else
       call mvbits(d,0,knob_width(j),p%initial,knob_offset(j))
    endif
  end subroutine
  subroutine set_patch(p,model,root_key,decoder)
    type(chip) p
    integer model,root_key,decoder,i,v(16)
    ! wave, colour, detune, gain, pan, echo, vibrato, pulse, room, A D S R
    integer,parameter :: table(13,instrument_count)=reshape([&
     5,6,1,18,16,2,0,5,6, 3,23,5,16, &
     5,10,2,16,15,3,1,7,5, 2,20,7,13, &
     5,13,0,12,17,4,0,13,8, 1,24,0,22, &
     4,14,2,14,16,3,0,14,6, 1,14,0,13, &
     4,9,1,14,16,1,2,5,5, 3,5,26,7, &
     6,5,7,13,16,1,3,9,8, 15,15,23,20, &
     1,9,3,20,16,3,0,5,4, 1,14,0,10, &
     0,8,1,16,15,2,5,8,6, 8,15,24,9, &
     3,8,2,12,16,3,1,7,4, 2,9,13,9, &
     2,8,1,11,15,2,2,3,4, 1,13,15,7, &
     6,4,10,14,16,2,4,3,9, 18,16,22,20, &
     1,5,0,23,16,0,0,8,1, 2,20,17,8, &
     3,4,6,16,16,0,0,8,1, 2,13,10,6, &
     8,9,0,26,16,0,0,8,0, 0,10,0,8, &
     9,13,0,23,16,0,0,8,3, 0,9,0,6, &
     7,15,0,12,19,0,0,8,1, 0,5,0,3, &
     7,13,0,11,13,2,0,8,5, 0,18,0,14, &
     2,5,5,15,16,3,2,10,4, 1,16,6,12],[13,instrument_count])
    v=[model-1,root_key,decoder,table(:,model)]
    p%arg=1;p%duty=1;p%initial=0
    do i=1,16
       call set_knob(p,i,v(i))
    enddo
  end subroutine
