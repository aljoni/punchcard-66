! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine draw_atlas
    integer i,j,k,a,b,c,d,x,y,u,v,w,h,west,span,stat
    integer,allocatable :: order_ids(:)
    logical ok
    character(72)msg
    pic=ink
    dock_x=0;dock_y=0
    call box(0,0,sw,28,paper)
    call stamp(12,7,'ADDRESS MAP',2,ink)
    call stamp(159,10,short(board%info%name,23),1,brown)
    call lamp(sw-192,14,merge(mint,orange,live))
    call stamp(sw-180,10,merge('LIVE  ','EDITOR',live),1,ink)
    call keycap(0,sw-112,5,102,'BACK   ESC',rust,'RETURN TO THE SAME WORKSPACE',19)
    west=sw-166
    call stamp(15,38,merge('SELECTION','ALL PARTS',only_selection)//'   '//num(limits(1))//','//num(limits(2))//&
         ' TO '//num(limits(3))//','//num(limits(4)),1,ice)
    w=sw-194;h=sh-158
    call panel_box(14,54,w+2,h+2,steelc,deep,ink)
    do i=1,7
       call box(15+i*w/8,55,1,h,slate)
    enddo
    do i=1,3
       call box(15,55+i*h/4,w,1,slate)
    enddo
    if(.not.only_selection.and.board%wiring%m>0.and.board%wiring%m<=3000)then
       associate(r=>board%wiring)
         call sorted_ids(r,order_ids,.false.,ok)
         if(ok)then
            do i=1,r%m
               j=index_id(r,r%l(i)%src,order_ids);k=index_id(r,r%l(i)%dst,order_ids)
               a=map_u(r%c(j)%x);b=map_v(r%c(j)%y)
               c=map_u(r%c(k)%x);d=map_v(r%c(k)%y)
               call line(a,b,c,d,mix(deep,lead_colour(r%l(i)%ch),90))
            enddo
         endif
       end associate
    endif
    do i=1,board%n
       if(only_selection.and.(patching_mode.or..not.marks(i)))cycle
       associate(p=>board%obj(i))
         x=map_u(p%x);y=map_v(p%y)
         if(p%k<=5)then
            span=min(22,1+(w-12)/(limits(3)-limits(1)))
            call box(x-span/2,y,span,3,frost)
         else
            c=gold
            if(p%k==robot)c=mint
            if(p%k==outlet.or.p%k==flag_part)c=orange
            call box(x-2,y-3,5,6,c)
         endif
       end associate
    enddo
    do i=1,board%wiring%n
       if(only_selection.and.(.not.patching_mode.or..not.chosen(i)))cycle
       associate(p=>board%wiring%c(i))
         x=map_u(p%x);y=map_v(p%y)
         c=merge(mint,sky,p%k>=g_high)
         if(live)then
            if(bits(i)/=0)c=lemon
         endif
         call box(x-1,y-1,3,3,c)
         if(map_ref==i)then
            call frame(x-4,y-4,9,9,orange)
            if(fx_mono)call frame(x-3,y-3,7,7,milk)
         endif
       end associate
    enddo
    do i=1,note_count(board)
       associate(m=>board%notes(i))
         if(m%id/=0.or.only_selection)cycle
         a=map_u(m%x);b=map_v(m%y);u=map_u(m%x2);v=map_v(m%y2)
         call frame(min(a,u)-3,min(b,v)-3,abs(u-a)+7,abs(v-b)+7,gold)
       end associate
    enddo
    x=map_u(panx);y=map_v(pany)
    call frame(x-2,y-2,5+map_u(panx+cw/zoom)-x,5+map_v(pany+chh/zoom)-y,paper)
    if(fx_mono)then
       call box(x-3,y-3,3,3,milk)
       call box(map_u(panx+cw/zoom)+1,map_v(pany+chh/zoom)+1,3,3,milk)
    endif
    if(inside(15,55,w,h))then
       call box(mx,55,1,h,orange);call box(15,my,w,1,orange)
    endif
    call stamp(west,38,'NAVIGATION',1,peach)
    call keycap(home_key,west,52,72,'ORIGIN',slate,'HOME / RETURN TO ZERO')
    call keycap(spawn_key,west+75,52,76,'SPAWN',slate,'SHIFT HOME / FIND UNIT 06')
    call keycap(all_map,west,71,72,'FIT ALL',teal,'F / FIT THE WHOLE CREATION')
    call keycap(selected_map,west+75,71,76,'FIT MARKED',teal,'SHIFT F / FIT SELECTED PARTS')
    call keycap(goto_key,west,90,72,'GO TO',orange,'CTRL OR COMMAND G / TYPE X,Y')
    call keycap(find_key,west+75,90,76,'FIND',orange,'SEARCH BY DEVICE NAME, TYPE OR ID')
    call stamp(west,117,'CONNECTIONS',1,peach)
    if(map_ref>0)call stamp(west+80,117,'ID '//num(board%wiring%c(map_ref)%id),1,ice)
    call keycap(1717,west,130,72,'< SOURCE',blue,'FOLLOW A WIRE TO ITS INPUT SOURCE')
    call keycap(follow_key,west+75,130,76,'OUTPUT >',blue,'FOLLOW A WIRE TO ITS DESTINATION')
    call keycap(tag_key,west,149,72,'NAME',blue,'GIVE THE SELECTED DEVICE A NAME')
    call keycap(mark_key,west+75,149,76,'BOOKMARK',gold,'NAME A SELECTION OR THE CURSOR POSITION')
    call keycap(box_key,west,173,72,'FENCE',rust,'SET SIDE WALLS, CEILING AND LOWER RECOVERY EDGE')
    call keycap(drop_key,west+75,173,76,'FALL LIMIT',rust,'CHOOSE HOW FAR UNIT 06 CAN FALL BEFORE RECOVERY')
    call keycap(expand_key,west,193,151,merge('EXPANDED  /  ON','EXPAND THIS BAY',board%wiring%wide),&
         merge(teal,orange,board%wiring%wide),'OPEN THE OLD EDGES / EXISTING PARTS STAY IN PLACE')
    y=sh-94
    call stamp(15,y,'BOOKMARKS',1,peach)
    call keycap(prior_key,87,y-4,21,'<',blue)
    call keycap(next_key,110,y-4,21,'>',blue)
    call keycap(erase_key,135,y-4,54,'REMOVE',rust,'ENTER THE NUMBER TO REMOVE / UNDO RESTORES IT')
    call stamp(200,y,'AT '//num(gx)//' / '//num(gy),1,frost)
    do j=1,4
       i=4*book_page+j
       if(i>note_count(board))exit
       associate(m=>board%notes(i))
         call keycap(1720+j,15+mod(j-1,2)*(w/2),y+15+18*((j-1)/2),w/2-3,&
           num(i)//' '//short(m%name,min(24,w/12-6)),blue,trim(m%name)//'   '//num(m%x)//' / '//num(m%y))
       end associate
    enddo
    if(note_count(board)==0)call stamp(15,y+23,'MARK A SELECTION TO NAME A REGION.',1,frost)
    msg=direction_note
    if(tooltip/=''.and..not.map_typing)msg=tooltip
    call stamp(14,sh-38,msg,1,ice)
    if(map_typing)then
       call box(14,sh-25,sw-117,19,paper)
       call stamp(20,sh-19,trim(entry)//'_',1,ink)
       call keycap(submit_key,sw-98,sh-25,83,'ENTER',mint,hgt=20)
    else
       if(fx_mono)then
          call stamp(14,sh-18,'CORNER DOTS  VIEW     FRAME  REGION     DOUBLE FRAME  TARGET',1,sand)
          return
       endif
       call stamp(14,sh-18,'CREAM FRAME  VIEW      GOLD  REGION      ORANGE  TARGET',1,sand)
    endif
  end subroutine
