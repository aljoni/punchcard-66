! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  logical function in_shop()
    in_shop=view==workbench.and..not.live
  end function
  logical function serviceable(i)
    integer i
    serviceable=.false.
    if(i<1.or.i>rack%n)return
    if(.not.transport(rack%c(i)%k))return
    serviceable=view==workbench.or.within_reach(rack%c(i))
  end function
  subroutine open_stock
    integer i,j,best,d
    if(in_shop())then
       proof_at=0;preview_valid=.false.;call prepare_desk
    endif
    if(.not.allocated(freight%bin))then
       call tell('PLACE A PAPER DEVICE FIRST');return
    endif
    call cancel_reset
    paper_open=.true.;paper_field=0;paper_message='';feed_unit=0;paper_page=1
    bag_no=1;tray_no=1;other_bag=0;draw_tool=0;strike=0;focus=0
    paper_armed=.false.;paper_tray=.false.;hole_zoom=1
    best=huge(1)
    do j=1,size(wiring_map%stations)
       i=wiring_map%stations(j)
       if(.not.serviceable(i))cycle
       if(view==workbench)then
          d=j
          if(i==test_pin)d=-1
       else
          d=abs(px-rack%c(i)%x*tile-128)+abs(py-(rack%c(i)%y+1)*tile)
       endif
       if(d<best)then
          best=d;feed_unit=i
       endif
    enddo
    if(in_shop())journal%slot=0
    if(in_shop().and.anchor>0.and.pointing)then
       i=at_device(gx,gy)
       if(serviceable(i))feed_unit=i
    endif
    if(feed_unit>0)then
       if(freight%bin(3*feed_unit-1)%n>0)tray_no=2
       if(freight%bin(3*feed_unit)%n>0)tray_no=3
       paper_tray=freight%bin(3*feed_unit-3+tray_no)%n>0.and.freight%bin(freight%base+1)%n==0
    endif
    call choose_pack
    nports=0;call cut_video
  end subroutine
  subroutine choose_pack
    card_no=1;hole_col=1;hole_row=1;paper_armed=.false.;paper_message=''
    if(feed_unit==0)paper_tray=.false.
    target_bin=merge(3*feed_unit-3+tray_no,freight%base+bag_no,paper_tray)
    if(paper_tray.and.tray_no==2)hole_col=position_of(bits(feed_unit))
    if(freight%bin(target_bin)%n==0.and.paper_page==2)paper_page=1
    call clamp_stock
  end subroutine
  subroutine clamp_stock
    integer n
    associate(b=>freight%bin(target_bin))
      n=columns_of(b)
      card_no=max(1,min(card_no,merge(b%n,1,b%form==card_form)))
      hole_col=max(1,min(n,hole_col))
      hole_row=max(1,min(merge(12,8,b%form==card_form),hole_row))
      sheet_left=min(max(0,n-80/hole_zoom),((hole_col-1)/(80/hole_zoom))*(80/hole_zoom))
    end associate
  end subroutine
  integer function empty_bag() result(q)
    do q=1,size(freight%bin)-freight%base
       if(freight%bin(q+freight%base)%n==0)return
    enddo
    if(.not.make_pocket(q+freight%base))q=0
  end function
  subroutine next_machine(dir)
    integer dir,i,j,l
    l=size(wiring_map%stations)
    if(l==0)return
    j=findloc(wiring_map%stations,feed_unit,dim=1)
    do i=1,l
       j=modulo(j+dir-1,l)+1
       if(.not.serviceable(wiring_map%stations(j)))cycle
       feed_unit=wiring_map%stations(j);tray_no=1
       if(freight%bin(3*feed_unit-1)%n>0)tray_no=2
       call choose_pack;return
    enddo
  end subroutine
  subroutine mount_stock
    ! A structural edit belongs to the existing editor transaction.
    call save_stock(board%wiring,freight)
    if(safe_layout(board))then
       call commit_edit(.true.)
    else
       call restore(before);call prepare_desk
       paper_message='CHECK HEAD POSITION, STOCK TYPE AND AVAILABLE MEMORY'
    endif
  end subroutine
  logical function transact(e) result(ok)
    type(handling) e
    if(view==workbench.and.paper_tray.and.live.and.any(e%op==[op_split,op_join,op_discard,op_loop]))then
       paper_message='MOVE TO YOUR BAG BEFORE CUTTING, JOINING OR DISCARDING';ok=.false.;return
    endif
    if(in_shop())then
       call edit_begin
       ok=handle_media(e,.true.)
       if(ok)then
          call mount_stock;ok=paper_message==''
       endif
    else if(view==workbench)then
       call record_frame
       ok=handle_media(e,.true.)
       if(.not.ok)call back(1)
    else
       ok=manual_frame(e,.true.)
    endif
    editor_sound=merge(clack,20,ok)
    if(ok)strike=9
  end function
  ! A creative brush stroke costs one editor snapshot. Gameplay records
  ! each actual removal separately and never offers a correction tool.
  subroutine lift_pen
    draw_tool=0
    if(.not.pen_dirty)return
    pen_dirty=.false.;call mount_stock
  end subroutine
  subroutine hit_stock(erase)
    logical erase,ok
    integer n
    n=holes(freight%bin(target_bin),card_no,hole_col)
    if(btest(n,hole_row-1).neqv.erase)return
    if(draw_tool/=0.and.in_shop())then
       if(.not.pen_dirty)call edit_begin
       ok=perforate(target_bin,card_no,hole_col,2**(hole_row-1),erase)
       if(ok)then
          pen_dirty=.true.;editor_sound=13;strike=9;paper_message=''
       endif
       return
    endif
    ok=transact(handling(merge(op_remove,op_hole,erase),target_bin,target_bin,card_no,hole_col,2**(hole_row-1)))
    if(.not.ok.and..not.in_shop())paper_message='PUNCH IN YOUR BAG AT A KEYPUNCH. HOLES ARE PERMANENT.'
  end subroutine
  subroutine paper_input(t)
    character(*) t
    integer n
    n=merge(16,24,paper_field==op_name)
    if(paper_field>=30)then
       if(verify(t,'0123456789')/=0)return
       n=7
    endif
    if(paper_cursor+len(t)>n.or..not.printable(t))return
    paper_text(paper_cursor+1:paper_cursor+len(t))=t
    paper_cursor=paper_cursor+len(t)
  end subroutine
  subroutine submit_paper
    integer code,k,v,s,a
    logical ok
    a=target_bin;code=paper_field;paper_field=0
    if(code<30)then
       ok=transact(handling(code,a,a,card_no,0,0,paper_text));return
    endif
    v=0
    read(paper_text,*,iostat=s)v
    if(s/=0.or.v<1.or.v>max_roll)then
       paper_message='ENTER A POSITIVE NUMBER UP TO '//num(max_roll);return
    endif
    select case(code)
    case(30:31)
       k=code-29
       if(a<=freight%base)then
          if(.not.compatible(rack%c(feed_unit)%k,blank_pack(k,min(v,2)),tray_no))then
             paper_message='CHECK MEDIUM AND SIZE. ONE CARD FITS IN THE HEAD.';return
          endif
       endif
       ok=transact(handling(op_stock,a,a,1,v,k))
       if(ok)paper_page=2
    case(32)
       if(v>columns_of(freight%bin(a)))then
          paper_message='OUTSIDE THIS PROGRAMME';return
       endif
       hole_col=v
    case(33)
       if(v>3600)then
          paper_message='USE 1 FOR MANUAL OR 2 TO 3600 FOR AUTOMATIC';return
       endif
       call edit_begin;board%wiring%c(feed_unit)%arg=v
       call commit_edit(.true.);call prepare_desk
    case(34)
       if(v>freight%bin(a)%n)return
       ok=transact(handling(op_shift,a,a,card_no,v))
       if(ok)card_no=v
    case(35)
       if(v<=freight%bin(a)%n)card_no=v
    end select
    call clamp_stock
  end subroutine
  subroutine place_packet(b)
    type(bundle) b
    integer q
    if(.not.in_shop())return
    q=empty_bag()
    if(q==0.or.freight%used+weight_of(b)>stock_budget)then
       paper_message='NO ROOM FOR THIS PROGRAMME';return
    endif
    call edit_begin
    freight%bin(freight%base+q)=b;freight%used=freight%used+weight_of(b)
    bag_no=q;paper_tray=.false.;call choose_pack;call mount_stock
  end subroutine
  subroutine paper_file(path)
    character(*) path
    type(bundle) b
    if(dialog==1)then
       dialog=0
       if(.not.unwrap(load_text(path,max_file),b))then
          paper_message='CANNOT READ THIS PROGRAMME / USE A P66PAPER FILE';return
       endif
       call place_packet(b)
    else
       call choose_path(path);paper_message=toast
    endif
  end subroutine
  subroutine socket_action(id)
    integer id,i,j,k,m,h
    i=feed_unit;j=mod(id,100)
    if(i==0)return
    if(live)then
       if(id>=300)return
       analysing=.true.
       call inspect_pin(i,j+merge(wiring_map%bank,0,id>=200))
       paper_message='TRACE ADDED TO ANALYSER';return
    endif
    if(.not.in_shop())return
    if(id>=200)then
       anchor=i;pin_no=j;part_no=-1
       if(id>=300)then
          part_no=-3;paper_message='SELECT A RECEIVER THEN CLICK ACCEPT CHUTE';return
       endif
       call close_stock
       call tell('CLICK AN INPUT OR PRESS B AT THE RECEIVING DEVICE')
    else if(anchor>0)then
       call edit_begin
       h=merge(5,channel,part_no==-3)
       do k=board%wiring%m,1,-1
          associate(w=>board%wiring%l(k))
            if(w%src/=rack%c(anchor)%id.or.w%op/=pin_no)cycle
            if(h==5.and.w%ch==5)call remove_lead(board%wiring,k)
          end associate
       enddo
       call connect(board%wiring,anchor,i,j,h,pin_no,bend)
       if(safe_layout(board))then
          call commit_edit(.true.);anchor=0;part_no=-1
          call prepare_desk
          paper_message='CONNECTED'
       else
          call restore(before);paper_message='INCOMPATIBLE TRANSPORT. CHECK CARD OR TAPE TYPE.'
       endif
    else
       paper_message='CHOOSE AN OUTPUT ON THE SOURCE FIRST'
    endif
  end subroutine
  subroutine close_stock
    call lift_pen
    paper_open=.false.;paper_field=0;draw_tool=0;focus=0;nports=0
    if(part_no==-3)then
       anchor=0;part_no=0
    endif
    if(in_shop())preview_valid=.false.
    call cut_video
  end subroutine
  subroutine paper_action(id)
    integer id,i,a,b,f,p,q,k,m,j
    logical ok,card,confirming
    type(bundle) parcel
    if(dialog/=0.or..not.paper_open)return
    call lift_pen
    if(paper_field/=0)then
       if(id==97)call submit_paper
       if(id==98)paper_field=0
       return
    endif
    if(id>=100)then
       call socket_action(id);return
    endif
    a=target_bin;f=feed_unit;b=3*f-3+tray_no;p=freight%base+bag_no
    card=freight%bin(a)%form==card_form
    confirming=paper_armed
    paper_armed=.false.;paper_message='';editor_sound=9;draw_tool=0
    k=0
    if(f>0)k=rack%c(f)%k
    select case(id)
    case(1)
       if(paper_page==1)then
          call close_stock
       else
          paper_page=1
       endif
    case(2:4)
       paper_page=id-1
       if(paper_page==2.and.freight%bin(a)%n==0)paper_page=1
       if(paper_page==3.and.f==0)paper_page=1
    case(5:6)
       call next_machine(merge(-1,1,id==5))
    case(7:8)
       q=max(1,bag_no+merge(-1,1,id==7))
       if(.not.make_pocket(freight%base+q))return
       bag_no=q;paper_tray=.false.;call choose_pack
    case(9)
       paper_tray=.false.;call choose_pack
    case(10:12)
       tray_no=id-9;paper_tray=.true.;call choose_pack
    case(13:14)
       if(id==13)then
          if(freight%bin(p)%n>0)then
             q=empty_bag()
             if(q==0)return
             p=freight%base+q
          endif
          ok=transact(handling(op_take,b,p))
          if(ok)bag_no=p-freight%base
       else
          ok=transact(handling(op_take,p,b))
       endif
       if(ok)then
          paper_tray=id==14;call choose_pack
       endif
    case(15:19)
       ok=transact(handling(op_home+id-15,b,b))
       if(ok)then
          paper_tray=.true.;tray_no=merge(3,2,id==17)
          call choose_pack
       endif
    case(20)
       ok=transact(handling(op_loop,a,a))
    case(21)
       ok=transact(handling(op_reverse,a,a))
    case(22,23)
       q=empty_bag()
       if(q==0)return
       ok=transact(handling(op_split,a,freight%base+q,1,merge(card_no,hole_col,card),id-22))
       if(ok)then
          paper_message='MOVED TO POCKET '//num(q);other_bag=q
          if(freight%bin(a)%n==0)then
             bag_no=q;paper_tray=.false.;call choose_pack
          endif
       endif
    case(24)
       other_bag=bag_no;paper_message='CHOOSE ANOTHER POCKET THEN USE INSERT'
    case(25)
       if(other_bag==0.or.other_bag==bag_no)then
          paper_message='MARK A DIFFERENT POCKET FIRST';return
       endif
       j=merge(card_no,hole_col,card)
       if(shift_down())j=0
       ok=transact(handling(op_join,a,freight%base+other_bag,1,j))
       if(ok)other_bag=0
    case(26)
       if(confirming)then
          ok=transact(handling(op_discard,a,a))
          if(ok)then
             paper_page=1;call choose_pack
          endif
       else
          paper_armed=.true.;paper_message='DISCARD ALL OF THIS ITEM? PRESS AGAIN TO CONFIRM'
       endif
    case(27)
       q=empty_bag()
       if(q==0)return
       ok=transact(handling(op_stock,freight%base+q,b,1,merge(1,rack%c(f)%arg,k==g_stock),merge(1,2,k==g_stock)))
       if(ok)then
          bag_no=q;paper_tray=.false.;call choose_pack
       endif
    case(28)
       parcel=freight%bin(a);call place_packet(parcel)
    case(29)
       dialog=1
    case(30:35,39:41)
       paper_field=merge(id,id-30,id<=35);paper_text='';paper_cursor=0
    case(36)
       extension='.p66paper';transfer_data=wrapping(freight%bin(a));dialog=2
    case(37)
       hole_zoom=mod(2*hole_zoom,7)
    case(38)
       q=empty_bag()
       if(q>0)then
          bag_no=q;paper_tray=.false.;call choose_pack
       endif
    case(42:43)
       card_no=card_no+merge(-1,1,id==42)
    case(44:45)
       hole_col=hole_col+merge(-1,1,id==44)*80/hole_zoom
    case(46:48)
       call edit_begin
       associate(d=>board%wiring%c(f))
         if(id==46)d%initial=ieor(d%initial,1)
         if(id==47)d%initial=ieor(d%initial,2)
         if(id==48)d%initial=iand(d%initial,3)+4*(hole_col-1)
       end associate
       call commit_edit(.true.);call prepare_desk
    case(49)
       call hit_stock(.false.)
    case(50:51)
       call edit_begin
       do j=board%wiring%m,1,-1
          associate(w=>board%wiring%l(j))
            if(w%ch==5.and.w%src==rack%c(f)%id.and.w%op==id-49)call remove_lead(board%wiring,j)
          end associate
       enddo
       call commit_edit(.true.);call prepare_desk
    case(52)
       paper_page=4
    case(53,54)
       i=paper_page;k=hole_col;m=hole_row;q=card_no
       call undo(merge(-1,1,id==53))
       call prepare_desk
       call close_stock
       if(allocated(freight%bin))then
          call open_stock
          if(i==2.and.a<=size(freight%bin))then
             if(freight%bin(a)%n>0)then
                if(a<=freight%base)then
                   feed_unit=(a+2)/3;tray_no=mod(a-1,3)+1;paper_tray=.true.
                else
                   bag_no=a-freight%base;paper_tray=.false.
                endif
                target_bin=a;paper_page=2;hole_col=k;hole_row=m;card_no=q;call clamp_stock
             endif
          endif
       endif
       return
    case(55)
       call close_stock
    case(56:60)
       q=5*((bag_no-1)/5)+id-55
       if(.not.make_pocket(freight%base+q))return
       bag_no=q;paper_tray=.false.;call choose_pack
    case(61:62)
       j=card_no+merge(-1,1,id==61)
       ok=transact(handling(op_shift,a,a,card_no,j))
       if(ok)card_no=j
    case(63)
       tray_no=2;paper_tray=.true.;call choose_pack
       if(freight%bin(target_bin)%n>0)paper_page=2
    end select
    call clamp_stock
    nports=0;focus=0
  end subroutine
  subroutine paper_keys
    integer t,k
    strike=max(0,strike-1)
    if(in_shop().and.dirty.and..not.pen_dirty)then
       since_save=since_save+1
       if(since_save>=1800)then
          if(.not.save_job(.false.,.true.))paper_message='AUTOSAVE UNAVAILABLE / EXPORT A COPY'
          since_save=0
       endif
    endif
    if(paper_field/=0)then
       if(hit(enter))call submit_paper
       if(hit(esc))paper_field=0
       if(hit(42).and.paper_cursor>0)then
          k=paper_cursor
          do while(k>1)
             t=ichar(paper_text(k:k))
             if(t<128.or.t>=192)exit
             k=k-1
          enddo
          paper_text(k:)='';paper_cursor=k-1
       endif
       return
    endif
    if(hit(5))then
       call close_stock;return
    endif
    if(hit(esc))then
       call paper_action(1);return
    endif
    if(hit(43).and.nports>0)then
       focus=modulo(focus-1+merge(-1,1,shift_down()),nports)+1;key_mode=.true.;return
    endif
    if(hit(enter).and.key_mode.and.focus>0.and.focus<=nports)then
       call paper_action(ports(1,focus));return
    endif
    if(paper_page==2)then
       hole_row=hole_row+merge(1,0,hit(down))-merge(1,0,hit(up))
       hole_col=hole_col+merge(1,0,hit(right))-merge(1,0,hit(left))
       if(hit(74))hole_col=1
       if(hit(77))hole_col=columns_of(freight%bin(target_bin))
       if(hit(75))call paper_action(44)
       if(hit(78))call paper_action(45)
       call clamp_stock
       if(hit(space))call hit_stock(.false.)
       if(hit(42).and.in_shop())call hit_stock(.true.)
       if(hit(kz))call paper_action(37)
    else
       if(hit(left))call paper_action(5)
       if(hit(right))call paper_action(6)
       if(hit(up))call paper_action(7)
       if(hit(down))call paper_action(8)
       if(hit(enter))call paper_action(3)
    endif
  end subroutine
  subroutine paper_pointer(button,edge)
    integer button,edge,i,j,x,y,w,r
    if(edge==-1)call lift_pen
    if(edge==1.and.button==1)then
       do i=nports,1,-1
          if(.not.inside(ports(2,i),ports(3,i),ports(4,i),ports(5,i)))cycle
          call paper_action(ports(1,i));return
       enddo
    endif
    if(paper_field/=0.or.paper_page/=2)return
    x=mx-(sw-512)/2-56;y=my-(sh-288)/2-71;w=hole_zoom*5
    if(x<0.or.x>=400.or.y<0.or.y>=108)return
    i=sheet_left+1+x/w
    if(i>columns_of(freight%bin(target_bin)))return
    j=y/9+1
    if(freight%bin(target_bin)%form/=card_form)then
       j=y/12+1
       if(j==4)return
       if(j>4)j=j-1
    endif
    if(edge==1)then
       if(button==1.or.button==3)draw_tool=button
    endif
    if(draw_tool==0)return
    hole_col=i;hole_row=j
    if(draw_tool==1.or.in_shop())call hit_stock(draw_tool==3)
  end subroutine
