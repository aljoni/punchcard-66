! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  function pack_line(b) result(text)
    type(bundle) b
    character(:),allocatable :: text
    select case(b%form)
    case(card_form)
       text=num(b%n)//' CARD'
       if(b%n/=1)text=text//'S'
    case(reels)
       text=num(b%n)//' TAPE'
    case default
       text=num(b%n)//' LOOP'
    end select
    if(b%n==0)text='EMPTY'
  end function
  subroutine little_pack(x,y,b)
    integer x,y,i,j
    type(bundle) b
    if(b%n==0)then
       call frame(x,y,20,12,steelc)
    else if(b%form==card_form)then
       do i=min(b%n-1,2),0,-1
          call box(x+i,y+i*2,21,11,ink)
          call box(x+i,y+i*2,21,9,merge(paper,brown,i==0))
       enddo
       call box(x,y,2,2,deep)
       do i=1,19
          do j=1,12
             if(btest(holes(b,1,i),j-1))call dot(x+i,y+1+(j-1)/2,ink)
          enddo
       enddo
    else
       call disk(x+9,y+5,8,paper);call disk(x+9,y+5,6,brown);call disk(x+9,y+5,2,ink)
       call box(x+9,y+11,14,2,paper)
       if(b%form==loops)call frame(x+15,y,8,12,paper)
    endif
  end subroutine
  subroutine stock_bench
    integer f,i,y,q,m,l,a,k,t,x
    character(12),parameter :: slots(3)=[character(12)::'INPUT','HEAD','OUTPUT']
    character(12) tray
    character(42) status
    logical locked,head_on
    f=feed_unit;a=target_bin
    call panel_box(9,34,227,162,steelc,deep,ink)
    call stamp(18,44,merge('STARTING BAG','UNIT 06 BAG ',in_shop()),1,mint)
    call keycap(7,141,39,21,'<',blue,'UP / PREVIOUS POCKET')
    call keycap(8,164,39,21,'>',blue,'DOWN / NEXT POCKET')
    call keycap(38,187,39,42,'FREE',slate,'JUMP TO THE FIRST FREE POCKET')
    do i=1,5
       y=59+(i-1)*26
       q=5*((bag_no-1)/5)+i
       if(q+freight%base>size(freight%bin))exit
       associate(b=>freight%bin(q+freight%base))
         call keycap(55+i,15,y,214,'',merge(teal,slate,bag_no==q),'SELECT POCKET '//num(q),24)
         if(bag_no==q.and..not.paper_tray)call frame(16,y,212,23,lemon)
         if(inside(15,y,214,24).and..not.key_mode.or.key_mode.and.focus==nports)call box(17,y+1,210,21,blue)
         call stamp(21,y+8,num(q),1,milk)
         call little_pack(53,y+6,b)
         if(b%n==0)then
            call stamp(85,y+8,'EMPTY',1,frost)
         else
            call stamp(85,y+3,short(b%title,20),1,paper)
            call stamp(85,y+13,pack_line(b),1,milk)
         endif
         if(q==other_bag)call stamp(212,y+8,'*',1,lemon)
       end associate
    enddo
    call panel_box(241,34,262,162,steelc,deep,ink)
    if(f==0)then
       call center(372,73,'AWAY FROM MACHINERY',1,gold)
       call center(372,96,'CARRY PAPER TO A READER OR PUNCH.',1,milk)
       call center(372,110,'MOVE CLOSE AND OPEN PAPER.',1,ice)
       call center(372,151,'YOU CAN STILL INSPECT YOUR BAG.',1,mint)
    else
       k=rack%c(f)%k
       locked=btest(rack%c(f)%initial,0).and.view/=workbench
       call keycap(5,248,39,22,'<',blue,'PREVIOUS MACHINE IN REACH')
       call keycap(6,473,39,22,'>',blue,'NEXT MACHINE IN REACH')
       call center(372,44,trim(device(k))//'  NO '//num(rack%c(f)%id),1,paper)
       do i=1,merge(3,1,k<g_bin)
          y=59+24*(i-1);l=3*f-3+i
          tray=slots(i)
          if(k>=g_bin)tray='STORAGE'
          associate(b=>freight%bin(l))
            call keycap(9+i,248,y,247,'',merge(teal,slate,tray_no==i),'SELECT '//trim(tray)//' TRAY',22)
            if(paper_tray.and.tray_no==i)call frame(249,y,245,21,lemon)
            if(inside(248,y,247,22).and..not.key_mode.or.key_mode.and.focus==nports)call box(250,y+1,243,19,blue)
            call stamp(255,y+7,tray,1,milk);call little_pack(305,y+5,b)
            call stamp(338,y+7,pack_line(b),1,milk)
            if(i==2.and.b%n>0)call stamp(416,y+7,'AT '//num(position_of(bits(f))),1,lemon)
          end associate
       enddo
       status='READY'
       if(btest(bits(f),30))status='CHECK MEDIA'
       if(btest(bits(f),29))status='BLOCKED'
       if(locked)status='LOCKED'
       call lamp(257,138,merge(mint,orange,status=='READY'))
       call stamp(269,135,status,1,paper)
       if(k<g_bin)then
          if(rack%c(f)%arg==1)then
             call stamp(410,135,'EDGE DRIVE',1,ice)
          else
             call stamp(410,135,'AUTO '//num(rack%c(f)%arg)//' T',1,ice)
          endif
       else
          if(k==g_press)call center(372,97,'HAND PUNCH AND TAPE SPLICER',1,ice)
          if(k==g_bin)call center(372,97,'STORE OR FEED TO CHUTE A OR B',1,ice)
          if(k>=g_stock)call center(372,97,'SUPPLY / SELECT A POCKET FOR STOCK',1,ice)
          if(k>=g_stock.and.btest(rack%c(f)%initial,1))call keycap(27,265,110,213,'DRAW FRESH STOCK',gold)
          if(k==g_press)call center(372,117,'SELECT PAPER IN YOUR BAG TO PUNCH.',1,lemon)
       endif
       if(.not.locked)then
          call keycap(13,248,149,116,'< TAKE TO BAG',mint,'MOVE THE SELECTED TRAY TO AN EMPTY POCKET',19)
          call keycap(14,366,149,129,'PUT IN TRAY >',gold,'CHOOSE A POCKET AND AN EMPTY TRAY FIRST',19)
          if(k<g_bin)then
             call keycap(16,248,171,46,'LOAD',blue,'FEED THE FIRST CARD OR REEL FROM INPUT INTO THE HEAD',18)
             call keycap(17,296,171,48,'EJECT',blue,'SEND THE HEAD CONTENTS TO OUTPUT OR A CHUTE',18)
             call keycap(15,346,171,47,'HOME',blue,'WIND BACK TO THE FIRST COLUMN',18)
             call keycap(18,395,171,46,'STEP',blue,'ADVANCE ONE COLUMN',18)
             if(k==g_punch.or.k==g_tpunch)call keycap(19,443,171,52,'FIRE',orange,'PUNCH THE ACTIVE INPUTS',18)
          else if(k/=g_press)then
             call keycap(17,248,171,247,'FEED TO CHUTE',blue,'SEND ONE ITEM ALONG THE SELECTED CHUTE',18)
          endif
       else
          call center(372,166,'REMOTE CONTROL ONLY',1,orange)
       endif
    endif
    associate(b=>freight%bin(a))
      if(b%n>0)then
         call keycap(3,11,201,140,'INSPECT / PUNCH',orange,'OPEN THE SELECTED PROGRAMME',25)
         if(b%form==card_form)then
            call keycap(21,154,201,82,'REVERSE',teal,'REVERSE THE ENTIRE STACK',25)
         else
            call keycap(20,154,201,82,merge('OPEN LOOP','MAKE LOOP',b%form==loops),teal,'JOIN OR OPEN THE ENDS',25)
         endif
         call keycap(39,239,201,78,'RENAME',blue,'NAME THIS STACK OR REEL',25)
         call keycap(36,320,201,78,'EXPORT',blue,'SAVE AN INDEPENDENT PAPER FILE',25)
         call keycap(26,401,201,100,merge('CONFIRM','DISCARD',paper_armed),rust,'DISCARD THE SELECTED ITEM',25)
         if(.not.paper_tray)then
            call keycap(24,11,231,99,'MARK',slate,'MARK THE POCKET TO INSERT INTO ANOTHER STACK OR REEL',21)
            call keycap(25,113,231,123,'INSERT MARKED',slate,'INSERT AFTER SELECTION / SHIFT INSERTS AT FRONT',21)
         endif
         if(in_shop())call keycap(28,239,231,100,'DUPLICATE',teal,'COPY TO A FREE POCKET',21)
      else
         if(in_shop())then
            call keycap(30,11,201,151,'+ CARDS',orange,'ENTER THE NUMBER OF CARDS',25)
            call keycap(31,165,201,151,'+ PAPER TAPE',gold,'ENTER THE NUMBER OF POSITIONS',25)
         else
            call center(168,213,'SELECT A TRAY OR POCKET TO INSPECT ITS CONTENTS.',1,ice)
         endif
      endif
    end associate
    if(in_shop())then
       call keycap(29,342,231,82,'IMPORT',teal,'OPEN A PROGRAMME IN AN EMPTY POCKET',21)
       call keycap(53,427,231,35,'<',blue,'UNDO LAST EDIT',21)
       call keycap(54,465,231,36,'>',blue,'REDO LAST EDIT',21)
    endif
  end subroutine
  subroutine punch_desk
    integer i,j,k,v,a,x,y,z,w,h,r,c,n,t,first,last
    character(12) bits_line
    character(160) item
    character(2) row
    character(24) label_text
    logical card
    associate(b=>freight%bin(target_bin))
      card=b%form==card_form
      w=5*hole_zoom;h=merge(9,12,card);r=merge(12,8,card)
      first=1+sheet_left;last=min(sheet_left+400/w,columns_of(b))
      call panel_box(9,33,494,166,steelc,slate,ink)
      call box(18,40,476,151,ink)
      call box(21,40,470,148,paper)
      if(card)then
         do i=0,11
            call box(21,40+i,12-i,1,slate)
         enddo
         item=piece(b,card_no);label_text=item(121:136)
         if(label_text=='')label_text=b%title
         call stamp(43,45,short(label_text,24),1,ink)
         call stamp(216,45,short(item(137:160),24),1,brown)
         call stamp(378,45,num(card_no)//' OF '//num(b%n),1,ink)
      else
         call stamp(36,45,short(b%title,24),1,ink)
         call stamp(228,45,merge('LOOP >','REEL >',b%form==loops)//'   '//num(b%n)//' POSITIONS',1,brown)
         call box(21,109,470,9,peach)
      endif
      call box(32,56,448,1,brown)
      call box(56+(hole_col-first)*w,58,w,123,peach)
      do i=first,last
         x=56+(i-first)*w
         if(mod(i-1,10)==0.or.i==first)then
            call stamp(x,60,num(i),1,brown)
            call box(x-1,69,1,112,mix(paper,brown,65))
         endif
         v=holes(b,card_no,i)
         if(.not.card)call disk(x+w/2,113,1,ink)
         do j=1,r
            y=71+(j-1)*h
            if(.not.card.and.j>3)y=y+h
            if(btest(v,j-1))then
               call box(x+1,y+1,w-2,h-2,brown)
               call box(x+1,y+1,w-2,h-3,ink)
            else
               call box(x+w/2-1,y+h/2,2,1,mix(paper,brown,104))
            endif
            if(i==hole_col.and.j==hole_row)then
               call frame(x-1,y-1,w+2,h+2,rust)
               if(strike>0)call frame(x-2,y-2,w+4,h+4,orange)
            endif
         enddo
      enddo
      do j=1,r
         y=71+(j-1)*h
         if(.not.card.and.j>3)y=y+h
         row=row_id(j)
         if(.not.card)row=num(j)
         c=merge(rust,brown,j==hole_row)
         if(j==hole_row)call box(24,y,28,h,peach)
         call center(39,y+(h-7)/2,row,1,c)
         call center(473,y+(h-7)/2,row,1,c)
      enddo
      x=56+(hole_col-first)*w+w/2
      call box(x-4,183,9,7,rust);call box(x-1,180,3,5,ink)
      if(paper_tray.and.tray_no==2)then
         i=position_of(bits(feed_unit))
         if(i>=first.and.i<=last)call box(56+(i-first)*w,68,w,3,ink)
      endif
      bits_line='';v=holes(b,card_no,hole_col)
      do i=1,r
         bits_line(i:i)=merge('1','0',btest(v,i-1))
      enddo
      row=row_id(hole_row)
      if(.not.card)row=num(hole_row)
      call keycap(32,11,202,93,'COL '//num(hole_col),blue,'GO TO A COLUMN',18)
      call stamp(110,208,'ROW '//row,1,paper)
      call stamp(163,208,bits_line//'  = '//num(v),1,mint)
      call keycap(44,292,202,22,'<',blue,'PAGE LEFT',18)
      call keycap(37,316,202,51,num(hole_zoom)//'X',teal,'Z / CHANGE MAGNIFICATION',18)
      call keycap(45,369,202,22,'>',blue,'PAGE RIGHT',18)
      call keycap(49,394,202,107,cap(ctx_punch,5,8)//' PUNCH',orange,'PUNCH AT CURSOR',18)
      if(card)then
         call keycap(42,11,223,23,'<',blue,'PREVIOUS CARD',18)
         call keycap(35,36,223,65,'NO '//num(card_no),teal,'GO TO CARD NUMBER / FIRST FEEDS FIRST',18)
         call keycap(43,103,223,23,'>',blue,'NEXT CARD',18)
         call keycap(41,129,223,56,'NAME',slate,'NAME THIS CARD',18)
         call keycap(40,188,223,56,'LABEL',slate,'ADD A NOTE',18)
         call keycap(34,247,223,72,'MOVE TO',teal,'REORDER THIS CARD',18)
         call keycap(23,322,223,78,'PULL ONE',teal,'REMOVE THIS CARD TO A FREE POCKET',18)
      else
         call keycap(20,11,223,115,merge('OPEN LOOP','MAKE LOOP',b%form==loops),teal,hgt=18)
         call keycap(39,129,223,95,'NAME REEL',blue,hgt=18)
      endif
      call keycap(22,403,223,98,merge('SPLIT HERE','CUT HERE  ',card),teal,'SEPARATE AFTER CURRENT CARD OR COLUMN',18)
      if(in_shop())then
         call keycap(53,11,244,62,'UNDO',blue)
         call keycap(54,76,244,62,'REDO',blue)
         if(paper_tray.and.tray_no==2)call keycap(48,141,244,126,'SET START HERE',blue)
      else
         call stamp(13,250,'HOLES ARE PERMANENT. PUNCH IN YOUR BAG AT A KEYPUNCH.',1,ice)
      endif
      if(.not.paper_tray.and.other_bag>0)call keycap(25,365,244,136,'INSERT BAG '//num(other_bag),teal)
    end associate
  end subroutine
  subroutine socket_panel
    character(9),parameter :: contacts(8)=[character(9)::'PRESENT','VALID','END','EMPTY','READY','BLOCK','FIRST','ERROR']
    character(6),parameter :: actions(6)=[character(6)::'STEP','HOME','LOAD','EJECT','B PATH','FIRE']
    integer i,f,k,n,v,x,y,l,z,c,h,m,j
    character(9) label_text
    character(48) msg
    f=feed_unit;k=rack%c(f)%k;n=channels(k)
    call keycap(5,10,36,32,'<',teal,'PREVIOUS DEVICE',18)
    call keycap(6,470,36,32,'>',teal,'NEXT DEVICE',18)
    call center(256,42,trim(device(k))//'  NO '//num(rack%c(f)%id)//'    HEAD '//num(position_of(bits(f))),1,paper)
    do i=1,2
       x=10+247*(i-1)
       call panel_box(x,59,245,130,steelc,deep,ink)
       call stamp(x+9,65,merge('> IN  /  DRIVE','OUT > /  SENSE',i==1),1,merge(ice,gold,i==1))
       do j=1,merge(inputs(rack%c(f)),outputs(rack%c(f)),i==1)
          h=merge(6,n,i==1)
          if(i==1.and.j<=6)then
             label_text=actions(j)
             if(k>=g_bin.and.(j==2.or.j==3))cycle
          else if(i==2.and.j>n)then
             label_text=contacts(j-n)
          else
             if(i==2.and.k/=g_reader.and.k/=g_tread)cycle
             m=merge(j-6,j,i==1)
             label_text='ROW '//row_id(m)
             if(n==8)label_text='BIT '//num(m)
          endif
          v=volts(wiring_map%net(((2*f-2)+(i-1))*wiring_map%bank+j))
          l=x+5+118*((j-1)/10);y=77+11*mod(j-1,10)
          if(i==1.and.j>6)then
             l=x+5+118*mod(j-7,2);y=121+11*((j-7)/2)
          else if(i==1)then
             l=x+5+118*mod(j-1,2);y=77+11*((j-1)/2)
          endif
          msg='INPUT  /  CLICK TO COMPLETE A SIGNAL WIRE'
          if(i==2)msg='OUTPUT  /  CLICK THEN CHOOSE DESTINATION'
          if(live)msg='ADD TO LOGIC ANALYSER'
          if(view==running)msg='1 HIGH    0 LOW'
          call keycap(i*100+j,l,y,116,'',merge(teal,slate,v==1),msg,11)
          if(inside(l,y,116,11).and..not.key_mode.or.key_mode.and.focus==nports)call box(l+1,y+1,114,9,blue)
          call stamp(l+6,y+2,two(j),1,frost)
          call stamp(l+28,y+2,label_text,1,milk)
          call stamp(l+100,y+2,num(v),1,merge(lemon,ice,v==1))
       enddo
    enddo
    do j=1,2
       m=wiring_map%chute(j,f)
       msg=merge('A LOCAL','B STOP ',j==1)
       if(m>0)msg=merge('A > ','B > ',j==1)//num(rack%c((m+2)/3)%id)
       x=10+(j-1)*150
       call keycap(300+j,x,193,111,msg,teal,'PHYSICAL CHUTE. SELECT A DESTINATION WITH THE ARROWS.',19)
       if(in_shop())call keycap(49+j,x+113,193,34,'CUT',rust,'DETACH THIS CHUTE',19)
    enddo
    if(in_shop())then
       if(part_no==-3.and.anchor>0)then
          call keycap(101,312,193,190,'ACCEPT CHUTE',orange,'CONNECT TO THIS HOPPER',19)
       else
          call center(407,199,'CHUTES CARRY PAPER',1,mint)
       endif
       msg='EDGE ONLY'
       if(rack%c(f)%arg>1)msg='AUTO '//num(rack%c(f)%arg)//' T'
       if(k==g_coil)msg='LENGTH '//num(rack%c(f)%arg)
       call keycap(33,10,216,130,msg,blue,'1 MANUAL / 2 TO 3600 TICKS OR TAPE SUPPLY LENGTH',20)
       call keycap(46,143,216,101,merge('LOCKED','PUBLIC',btest(rack%c(f)%initial,0)),teal,'ALLOW HAND ACCESS',20)
       if(k<=g_tpunch.or.k>=g_stock)then
          msg=merge('MANUAL PUNCH','NO KEYPUNCH ',btest(rack%c(f)%initial,1))
          if(k>=g_stock)msg=merge('UNLIMITED','FINITE   ',btest(rack%c(f)%initial,1))
          call keycap(47,247,216,138,msg,teal,'SET SUPPLY OR HAND PUNCH PERMISSION',20)
       endif
       if(k<g_bin)call keycap(63,388,216,114,'VIEW HEAD',blue,hgt=20)
       call center(256,247,'WIRE FROM AN OUTPUT. USE THE ARROWS TO FIND AN INPUT.',1,ice)
    else
       call center(256,226,'CONTACTS ARE SAMPLED TOGETHER. SIGNALS CHANGE ON THE NEXT TICK.',1,ice)
       if(live)call center(256,244,'SELECT A CONTACT TO ADD A TRACE.',1,mint)
    endif
  end subroutine
  subroutine paper_screen
    character(64) msg
    character(24),parameter :: fields(30:35)=[character(24)::'NUMBER OF CARDS','TAPE LENGTH','GO TO COLUMN',&
         'DRIVE OR LENGTH','MOVE TO POSITION','GO TO CARD']
    integer i
    pic=ink
    dock_x=(sw-512)/2;dock_y=(sh-288)/2
    call panel_box(3,2,506,283,slate,deep,ink)
    call box(8,7,496,22,paper)
    call stamp(16,14,merge('PAPER / EDIT','PAPER / HOLD',in_shop()),1,ink)
    call keycap(2,99,9,69,'BAG',merge(orange,blue,paper_page==1),hgt=18)
    if(freight%bin(target_bin)%n>0)call keycap(3,170,9,102,'KEYPUNCH',merge(orange,blue,paper_page==2),hgt=18)
    if(feed_unit>0)call keycap(4,274,9,69,'PINS',merge(orange,blue,paper_page==3),hgt=18)
    call keycap(52,345,9,50,'HELP',teal,hgt=18)
    call keycap(55,397,9,101,'RETURN',rust,hgt=18)
    select case(paper_page)
    case(1)
       call stock_bench
       msg='CLICK A POCKET AND A TRAY TO TRANSFER. TIME IS PAUSED.'
    case(2)
       call punch_desk
       msg='ARROWS MOVE   SPACE PUNCH   Z ZOOM   ESC BAG'
       if(in_shop())msg='DRAG TO PUNCH   RIGHT ERASE   Z ZOOM   ESC BAG'
    case(3)
       call socket_panel;msg='1 SIGNAL HIGH   0 SIGNAL LOW   ESC BAG'
    case(4)
       call panel_box(11,38,490,218,blue,slate,ink)
       call stamp(28,51,'PAPER SCHOOL',2,paper)
       call stamp(28,82,'01   SELECT A TRAY. TAKE MOVES IT INTO YOUR BAG.',1,mint)
       call stamp(28,98,'02   AT A KEYPUNCH, OPEN THE CARD AND CLICK TO MAKE HOLES.',1,milk)
       call stamp(28,114,'03   SELECT A POCKET, THEN AN EMPTY HEAD. PUT IN TRAY.',1,milk)
       call stamp(28,130,'04   FOR A STACK USE INPUT. LOAD FEEDS THE FIRST CARD.',1,milk)
       call stamp(28,146,'05   STEP MOVES RIGHT. HOME RETURNS TO COLUMN ONE.',1,milk)
       call stamp(28,162,'06   EJECT SENDS A CARD TO OUTPUT OR DOWN A CHUTE.',1,milk)
       call stamp(28,178,'07   MARK ONE POCKET. INSERT INTO ANOTHER AFTER THE CURSOR.',1,milk)
       call stamp(28,194,'08   IN EDIT MODE SELECT AN EMPTY TRAY TO MAKE NEW STOCK.',1,milk)
       call stamp(28,210,'09   PINS SETS SPEED AND WIRING. CLICK AN OUTPUT FIRST.',1,milk)
       call stamp(28,234,'EACH ROW IS ONE SIGNAL. YOU DECIDE WHAT IT DOES.',1,gold)
       msg='TAB AND ENTER OPERATE ALL BUTTONS. ESC RETURNS TO BAG.'
    end select
    if(tooltip/='')msg=tooltip
    if(pad_hints())then
       if(paper_page==1.and.tooltip=='')msg='LB RB POCKET   '//cue(ctx_nav,10)//' PUNCH   TRIGGERS CYCLE'
       if(paper_page==2.and..not.panel_mode)msg=cap(ctx_punch,5,8)//' PUNCH  '//cap(ctx_punch,7,8)//&
          ' TOOLS  '//cap(ctx_punch,13,8)//' ZOOM   LT RT ENDS'
       if(paper_page==2.and.panel_mode)msg=cue(ctx_nav,10)//' RETURN TO CARD    TRIGGERS CYCLE'
    endif
    if(paper_message/='')msg=paper_message
    call box(8,264,496,16,ink)
    call center(256,269,msg,1,ice)
    if(paper_field/=0)then
       nports=0
       msg='NAME OR LABEL'
       if(paper_field>=30)msg=fields(paper_field)
       call panel_box(73,88,366,114,orange,deep,ink)
       call center(256,103,msg,1,peach)
       call box(91,121,330,22,paper)
       call stamp(102,128,trim(shown(paper_text))//'[',1,ink)
       call keycap(98,91,158,160,'ESC  CANCEL',slate,hgt=25)
       call keycap(97,257,158,164,'ENTER  APPLY',mint,hgt=25)
    endif
    dock_x=0;dock_y=0
  end subroutine
