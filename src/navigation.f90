! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! A survey is a projection of occupied records, never a world-sized image.
module navigation
  use patching
  implicit none
  logical :: atlas_open=.false.,only_selection=.false.,map_typing=.false.
  integer :: entry_end=0,limits(4),map_field=0,book_page=0,last_find=0,map_ref=0
  integer :: follow_pos=0,focus_id=0,sample_tick=0,sample_render=0
  character(48) :: entry=''
  character(72) :: direction_note=''
  character(24) :: last_query=''
  integer,parameter :: atlas=1700,home_key=1701,spawn_key=1702,all_map=1703,selected_map=1704, &
       goto_key=1705,find_key=1706,tag_key=1707,mark_key=1708,follow_key=1709,box_key=1710, &
       expand_key=1711,drop_key=1712,erase_key=1713,prior_key=1714,next_key=1715,submit_key=1716
contains
  subroutine extent(only,f,found)
    logical only,found
    integer f(4),i
    f=[horizon,horizon,-horizon,-horizon]
    do i=1,board%n
       if(only.and.(patching_mode.or..not.marks(i)))cycle
       associate(o=>board%obj(i))
         call include_point(o%x,o%y)
         call include_point(o%x+merge(0,o%w-1,o%k==laser)+ud(o%d)*o%travel,&
               o%y+merge(o%w-1,0,o%k==laser)+vd(o%d)*o%travel)
       end associate
    enddo
    do i=1,board%wiring%n
       if(only.and.(.not.patching_mode.or..not.chosen(i)))cycle
       call include_point(board%wiring%c(i)%x,board%wiring%c(i)%y)
    enddo
    found=f(1)<=f(3)
    if(.not.found)f=[0,2,31,15]
    if(f(1)==f(3))f(3)=f(3)+1
    if(f(2)==f(4))f(4)=f(4)+1
  contains
    subroutine include_point(x,y)
      integer x,y
      f=[min(f(1),x),min(f(2),y),max(f(3),x),max(f(4),y)]
    end subroutine
  end subroutine
  subroutine survey(only)
    logical only,ok
    call extent(only,limits,ok)
    only_selection=only.and.ok
    if(only.and..not.ok)then
       call extent(.false.,limits,ok)
       direction_note='SELECT PARTS BEFORE USING FIT SELECTION'
    endif
  end subroutine
  subroutine close_map
    atlas_open=.false.;map_field=0;map_typing=.false.;pointing=.false.
  end subroutine
  subroutine go_xy(x,y)
    integer x,y
    gx=x;gy=y
    panx=x-cw/(2*zoom);pany=y-chh/(2*zoom)
    call clamp_camera
    call close_map
  end subroutine
  subroutine visit_chip(j)
    integer j
    if(j<=0.or.j>board%wiring%n)return
    patching_mode=.true.
    associate(p=>board%wiring%c(j))
      call go_xy(p%x,p%y)
      test_pin=j;terminal=merge(wiring_map%bank+1,1,outputs(p)>0)
      if(.not.live.and.anchor==0)then
         chosen=.false.;chosen(j)=.true.;part_no=0
      endif
      call tell(trim(device(p%k))//'  ID '//num(p%id)//'   X '//num(gx)//'  Y '//num(gy))
    end associate
  end subroutine
  subroutine fit_area(only)
    logical only
    integer scale
    call survey(only)
    if(only.and..not.only_selection)return
    scale=min(cw/(limits(3)-limits(1)+1),chh/(limits(4)-limits(2)+1))
    if(scale<12)then
       atlas_open=.true.
       direction_note='OVERVIEW / CLICK A REGION TO OPEN AT EDITING SCALE'
       return
    endif
    zoom=min(96,12*(scale/12))
    call go_xy((limits(1)+limits(3))/2,(limits(2)+limits(4))/2)
    panx=limits(1)-(cw/zoom-1-limits(3)+limits(1))/2
    pany=limits(2)-(chh/zoom-1-limits(4)+limits(2))/2
    call clamp_camera
  end subroutine
  integer function map_u(x)
    integer x
    map_u=21+int(int(max(limits(1),min(limits(3),x))-limits(1),8)*(sw-206)/(limits(3)-limits(1)))
  end function
  integer function map_v(y)
    integer y
    map_v=61+int(int(max(limits(2),min(limits(4),y))-limits(2),8)*(sh-170)/(limits(4)-limits(2)))
  end function
  subroutine jump_map(x,y)
    integer x,y,u,v,i,best
    u=limits(1)+nint(real((limits(3)-limits(1))*int(max(0,min(sw-206,x-21)),8),8)/(sw-206))
    v=limits(2)+nint(real((limits(4)-limits(2))*int(max(0,min(sh-170,y-61)),8),8)/(sh-170))
    ! Quantisation can put a click thousands of cells from the drawn dot.
    best=37
    do i=1,board%n
       if(only_selection.and.(patching_mode.or..not.marks(i)))cycle
       call near_dot(board%obj(i)%x,board%obj(i)%y)
    enddo
    do i=1,board%wiring%n
       if(only_selection.and.(.not.patching_mode.or..not.chosen(i)))cycle
       call near_dot(board%wiring%c(i)%x,board%wiring%c(i)%y)
    enddo
    call go_xy(u,v)
  contains
    subroutine near_dot(a,b)
      integer a,b,r2
      r2=(map_u(a)-x)**2+(map_v(b)-y)**2
      if(r2>=best)return
      u=a;v=b;best=r2
    end subroutine
  end subroutine
  logical function arguments(s,v)
    character(*)s
    integer v(:),i,j,n,k,sgn
    arguments=.false.;v=0;j=1;n=0;sgn=1
    do i=1,len_trim(s)+1
       k=0
       if(i<=len_trim(s))k=ichar(s(i:i))
       select case(k)
       case(45)
          if(n/=0.or.sgn==-1)return
          sgn=-1
       case(48:57)
          if(n>=7)return
          n=n+1;v(j)=10*v(j)+k-48
          if(v(j)>horizon)return
       case(0,32,44)
          if(n==0.and.k==32.and.sgn==1)cycle
          if(n==0)return
          v(j)=v(j)*sgn;sgn=1;n=0
          if(k==0)then
             arguments=j==size(v);return
          endif
          j=j+1
          if(j>size(v))return
       case default
          return
       end select
    enddo
  end function
  function capitals(s) result(t)
    character(*) s
    character(len(s)) t
    integer i,k
    t=s
    do i=1,len_trim(s)
       k=ichar(s(i:i))
       if(k>=97.and.k<=122)t(i:i)=achar(k-32)
    enddo
  end function
  subroutine map_text(s,del)
    character(*)s
    logical del
    integer n
    n=entry_end
    if(del)then
       entry_end=max(n-1,0);entry=entry(:entry_end)
    else if(verify(s,'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789,.-_ /')==0)then
       if(n+len(s)<=len(entry))then
          entry=entry(:n)//capitals(s);entry_end=n+len(s)
       endif
    endif
  end subroutine
  subroutine store_mark(j)
    integer j,i,n,stat,f(4)
    logical ok
    type(landmark),allocatable::tmp(:)
    n=note_count(board)
    if(n>=4096)then
       direction_note='BOOK FULL / REMOVE AN OLD ENTRY FIRST';return
    endif
    if(len_trim(entry)>24.or.entry=='')then
       direction_note='ENTER A NAME OF UP TO 24 CHARACTERS';return
    endif
    allocate(tmp(n+1),stat=stat)
    if(stat/=0)then
       direction_note='LOW MEMORY / SAVE YOUR WORK';return
    endif
    if(n>0)tmp(:n)=board%notes
    f=[gx,gy,gx,gy]
    if(j==0)then
       call extent(.true.,f,ok)
       if(.not.ok)f=[gx,gy,gx,gy]
    endif
    i=n+1
    if(j/=0)then
       do i=1,n
          if(tmp(i)%id==j)exit
       enddo
    endif
    tmp(i)=landmark(f(1),f(2),f(3),f(4),j,entry)
    call edit_begin
    board%notes=tmp(:max(n,i))
    call commit_edit(.false.)
    book_page=(i-1)/4;direction_note='SAVED IN THIS CREATION / UNDO TO REVERSE'
    map_field=0;map_typing=.false.
  end subroutine
  subroutine search_sheet
    integer i,j,k
    character(24) needle
    needle=adjustl(entry)
    if(needle=='')return
    if(needle/=last_query)last_find=0
    last_query=needle
    associate(r=>board%wiring)
      do i=1,r%n
         j=1+mod(last_find+i-1,r%n)
         associate(p=>r%c(j))
           if(trim(needle)==num(p%id).or.index(device(p%k),trim(needle))>0)then
              last_find=j;call visit_chip(j);return
           endif
         end associate
      enddo
      do i=1,note_count(board)
         associate(m=>board%notes(i))
           if(index(m%name,trim(needle))==0)cycle
           if(m%id/=0)then
              k=index_id(r,m%id)
              if(k>0)then
                 call visit_chip(k);return
              endif
           endif
           call go_xy(m%x,m%y);return
         end associate
      enddo
    end associate
    direction_note='NO MATCH / TRY CLOCK OR A DEVICE ID'
  end subroutine
  subroutine follow_connection(backwards)
    logical backwards
    integer i,j,k,id
    associate(r=>board%wiring)
      if(map_ref<=0.or.map_ref>r%n)return
      id=r%c(map_ref)%id
      if(focus_id/=id)follow_pos=0
      focus_id=id
      do i=1,r%m
         j=1+mod(follow_pos+i-1,r%m)
         associate(w=>r%l(j))
           if(merge(w%dst,w%src,backwards)/=id)cycle
           k=index_id(r,merge(w%src,w%dst,backwards))
           follow_pos=j;call visit_chip(k);return
         end associate
      enddo
      direction_note='NO WIRE IN THIS DIRECTION / TRY THE OTHER ARROW'
    end associate
  end subroutine
  subroutine map_action(id)
    integer id,i,k,v(4),row
    if(id==atlas)then
       atlas_open=.true.;book_page=0;map_field=0;map_typing=.false.;map_ref=test_pin
       if(map_ref>board%wiring%n)map_ref=0
       if(.not.live.and.patching_mode.and.any(chosen))map_ref=findloc(chosen,.true.,dim=1)
       if(map_ref>board%wiring%n)map_ref=0
       direction_note='CLICK THE MAP TO TRAVEL. ESC RETURNS TO YOUR DESK.'
       call survey(.false.);return
    endif
    if(id==0)then
       call close_map;return
    endif
    if(id==submit_key)then
       select case(map_field)
       case(goto_key)
          if(.not.arguments(entry,v(:2)))then
             direction_note='USE X,Y WITHIN PLUS OR MINUS 4000000';return
          endif
          if(.not.board%wiring%wide)then
             if(v(1)<0.or.v(1)>=patch_width(board%wiring,board%width).or.v(2)<2.or.v(2)>board%wiring%rows+1)then
                direction_note='OUTSIDE THE SHEET / SELECT EXPAND FIRST';return
             endif
          endif
          call go_xy(v(1),v(2))
       case(find_key)
          call search_sheet
       case(tag_key,mark_key)
          k=0
          if(map_field==tag_key.and.map_ref>0)k=board%wiring%c(map_ref)%id
          call store_mark(k)
       case(box_key,drop_key)
          if(map_field==box_key)then
             if(trim(entry)=='CLEAR')then
                v=[-horizon,-horizon,horizon,horizon]
             else if(.not.arguments(entry,v))then
                direction_note='USE LEFT,TOP,RIGHT,BOTTOM OR CLEAR';return
             endif
             if(v(1)>=v(3).or.v(2)>=v(4))then
                direction_note='PLACE THE LOWER RIGHT CORNER AFTER THE TOP LEFT';return
             endif
             call edit_begin;board%wiring%bounds(1:4)=v
          else
             if(.not.arguments(entry,v(:1)))then
                direction_note='USE A NUMBER FROM 4 TO 4000000';return
             endif
             if(v(1)<4)then
                direction_note='TYPE A FALL DISTANCE OF AT LEAST 4 CELLS';return
             endif
             call edit_begin;board%wiring%bounds(5)=v(1)
          endif
          call commit_edit(.true.);call close_map
       case(erase_key)
          if(.not.arguments(entry,v(:1)))return
          i=v(1)
          if(i<1.or.i>note_count(board))then
             direction_note='ENTER THE NUMBER BESIDE THE BOOKMARK';return
          endif
          call edit_begin
          board%notes=[board%notes(:i-1),board%notes(i+1:)]
          call commit_edit(.false.);call close_map
       end select
       return
    endif
    map_typing=.false.;map_field=0
    select case(id)
    case(home_key)
       call go_xy(0,0)
    case(spawn_key)
       do i=1,board%n
          if(board%obj(i)%k/=robot)cycle
          call go_xy(board%obj(i)%x,board%obj(i)%y);return
       enddo
       direction_note='NO ROBOT ON THIS SHEET / TRY ORIGIN'
    case(all_map,selected_map)
       call fit_area(id==selected_map)
    case(follow_key,1717)
       call follow_connection(id==1717)
    case(1721:1724)
       row=4*book_page+id-1720
       if(row>note_count(board))return
       associate(m=>board%notes(row))
         if(m%id>0)then
            k=index_id(board%wiring,m%id)
            if(k>0)then
               call visit_chip(k);return
            endif
         endif
         call go_xy((m%x+m%x2)/2,(m%y+m%y2)/2)
       end associate
    case(prior_key,next_key)
       book_page=max(0,min((note_count(board)-1)/4,book_page+merge(1,-1,id==next_key)))
    case default
       if(id/=goto_key.and.id/=find_key)then
          if(live)then
             direction_note='RETURN TO EDITING TO CHANGE YOUR CREATION';return
          endif
          if(.not.board%wiring%wide)then
             if(id/=expand_key)then
                direction_note='CHOOSE EXPAND FIRST / UNDO RESTORES THE ORIGINAL LIMITS';return
             endif
             call edit_begin;board%wiring%wide=.true.;call commit_edit(.true.)
             direction_note='OPEN WORLD / PAN IN ANY DIRECTION. UNDO TO RESTORE WALLS.';return
          endif
       endif
       entry='';entry_end=0
       select case(id)
       case(expand_key)
          direction_note='ALREADY EXPANDED / USE FENCE TO SET PLAY BOUNDARIES';return
       case(goto_key)
          direction_note='ENTER X,Y  /  EXAMPLE  -1000000,24'
       case(find_key)
          direction_note='DEVICE ID, TYPE OR NAME / REPEAT FOR NEXT MATCH'
       case(mark_key)
          direction_note='NAME THIS SELECTION OR THE CURSOR POSITION'
       case(tag_key)
          if(map_ref==0)then
             direction_note='SELECT A DEVICE BEFORE OPENING MAP';return
          endif
          direction_note='NAME THE DEVICE / UP TO 24 CHARACTERS'
       case(box_key)
          direction_note='LEFT,TOP,RIGHT,BOTTOM IN CELLS OR TYPE CLEAR'
       case(drop_key)
          direction_note='MAXIMUM UNBROKEN FALL IN CELLS / NOW '//num(board%wiring%bounds(5))
       case(erase_key)
          direction_note='TYPE THE BOOKMARK NUMBER TO REMOVE THEN ENTER'
       case default
          return
       end select
       map_field=id;map_typing=.true.
    end select
  end subroutine
end module
