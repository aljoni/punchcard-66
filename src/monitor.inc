! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine display_lab
    character(12),parameter :: area(4)=[character(12)::'MENUS','GAME','DESIGNER','WORKBENCH']
    character(18),parameter :: section(4)=[character(18)::'COLOUR','LIGHT','GLASS','RESPONSE']
    character(62),parameter :: summary(11)=[character(62)::&
      'ORIGINAL ART. NO EFFECTS.','A LITTLE LIGHT AROUND LAMPS AND LIVE LEADS.',&
      'A CURVED TUBE WITH THREE COLOUR PHOSPHORS.','LONG GREEN TRAILS ON A DARK TERMINAL.',&
      'WARM GOLD TRACES ON SMOKED GLASS.','EIGHT SHADES OF INK. SLOW TO DARKEN AND FADE.',&
      'A SOFT BACKLIGHT WITH SLOW COLOUR CELLS.','A FINE GRID OF ORANGE GAS CELLS.',&
      'AN INSTRUMENT PANEL WITH A COOL CYAN GLOW.','CLEAN COLOUR WITH A FINE RGB MATRIX.',&
      'YOUR SAVED MIX FOR THIS SCREEN.']
    integer i,j,y,c,b,k(24),slot,tip_no
    character(16) val
    character(68) note
    nports=0;focus=0
    pic=ink
    k=knobs(fx_trial%area(lab_area));slot=fx_trial%area(lab_area)%slot
    call box(0,0,512,30,deep)
    call box(11,6,4,17,orange)
    call stamp(21,8,'DISPLAY LAB',2,paper)
    do i=1,4
       call keycap(2000+i,161+66*(i-1),5,64,area(i),merge(mint,slate,i==lab_area),hgt=20)
    enddo
    call keycap(2000,428,5,74,merge('LINKED 4','SEPARATE',fx_trial%linked),merge(teal,rust,fx_trial%linked),hgt=20)
    c=merge(orange,blue,lab_row==0)
    call keycap(2005,10,34,24,'<',c,hgt=22)
    call keycap(2006,36,34,212,two(slot)//'  '//trim(monitor_name(slot)),paper,hgt=22)
    call keycap(2006,250,34,24,'>',c,hgt=22)
    call panel_box(9,60,266,155,steelc,blue,deep)
    call lab_scene(lab_x,lab_y,clock60)
    call keycap(2009,10,218,83,merge('DEMO ','CHART',lab_pattern)//' '//cap(ctx_screen,7,6),teal,hgt=19)
    call keycap(2011,95,218,83,'SPLIT '//cap(ctx_screen,13,6),merge(gold,blue,lab_split>0),hgt=19)
    call keycap(2010,180,218,94,'CLASSIC '//cap(ctx_screen,8,6),merge(gold,blue,lab_compare),hgt=19)
    call keycap(2007,283,34,24,'<',teal,hgt=22)
    call keycap(2008,309,34,167,num(lab_page)//'/4   '//section(lab_page),slate,hgt=22)
    call keycap(2008,478,34,24,'>',teal,hgt=22)
    tip_no=0
    if(lab_row>0)tip_no=6*(lab_page-1)+lab_row
    do i=1,6
       y=60+26*(i-1);j=i+6*(lab_page-1)
       c=merge(orange,blue,i==lab_row)
       call box(283,y,219,24,deep)
       call box(283,y,3,24,c)
       call stamp(291,y+6,dials(j),1,merge(lemon,milk,i==lab_row))
       call region(2030+i,286,y,96,24)
       b=84*(k(j)-dial_min(j))/(dial_max(j)-dial_min(j))
       call box(291,y+17,84,2,slate)
       call box(291,y+17,b,2,merge(orange,teal,i==lab_row))
       if(inside(283,y,219,24))tip_no=j
       val=num(k(j))
       if(j==1)val=pigments(k(j))
       if(j==24)val=merge('FULL   ','ECONOMY',k(j)==2)
       if(j==19)val=num(k(j)*17)//' MS'
       if(j==20.or.j==21)val=num(k(j)*16)//' MS'
       if(k(j)==0.and.any(j==[6,7,10,11,13,16,17,18,19,20,21,22,23]))val='OFF'
       call keycap(2020+i,384,y,21,'-',c,hgt=24)
       call keycap(2030+i,406,y,74,val,slate,hgt=24)
       call keycap(2030+i,481,y,21,'+',c,hgt=24)
    enddo
    call keycap(2012,283,218,108,'PRESET RESET',blue,hgt=19)
    call keycap(2013,394,218,108,'CLASSIC ALL',rust,hgt=19)
    note=summary(slot)
    if(tip_no/=0)note=tips(tip_no)
    if(inside(10,60,264,155).or.inside(95,218,83,19))note='DRAG ACROSS THE TUBE TO COMPARE WITH CLASSIC.'
    if(inside(161,5,341,20))note='LINKED APPLIES ONE LOOK TO ALL FOUR SCREENS. L TO UNLINK.'
    if(inside(283,218,219,19))note='RESTORE THE PRESET OR RESET ALL FOUR SCREENS. ESC CANCELS.'
    call box(0,241,512,1,blue)
    call stamp(11,247,note,1,ice)
    if(adapted(ctx_screen))then
       call stamp(11,264,cap(ctx_screen,9,5)//' '//cap(ctx_screen,10,5)//' PAGE   '//cap(ctx_screen,11,6)//&
            ' PROFILE   '//cap(ctx_screen,12,4)//' LINK',1,paper)
       call stamp(11,276,cap(ctx_screen,13,5)//' SPLIT    HOLD VIEW + MENU FOR CLASSIC',1,frost)
       call keycap(1602,304,260,91,cap(ctx_screen,6,7)//' CANCEL',blue,hgt=23)
       call keycap(1601,398,260,104,cap(ctx_screen,5,8)//' APPLY',orange,hgt=23)
       return
    endif
    call stamp(11,264,'ARROWS  ADJUST   PG UP/DN  PAGE   TAB  SCREEN',1,paper)
    call stamp(11,276,'L  LINK   R  PRESET RESET   F12  SAFE CLASSIC',1,frost)
    call keycap(1602,304,260,91,'ESC CANCEL',blue,hgt=23)
    call keycap(1601,398,260,104,'ENTER APPLY',orange,hgt=23)
  end subroutine
  subroutine lab_scene(x,y,t)
    integer x,y,t,i,j,u,v,tone,a,b,z,h
    integer,parameter :: hues(8)=[milk,lemon,ice,mint,lilac,red,sky,ink]
    integer,parameter :: digits(0:9)=[63,6,91,79,102,109,125,7,127,111],hor(0:2)=[0,6,3]
    character(*),parameter :: scroll='   PC-66    /    UNIT 06 ONLINE    /    DISPLAY TEST    /   '
    call box(x,y,260,147,ink)
    if(lab_pattern)then
       do i=0,7
          call box(x+2+i*32,y+3,32,62,hues(i+1))
          call box(x+2+i*32,y+65,32,11,hues(8-i))
       enddo
       do i=0,255
          call box(x+2+i,y+81,1,20,i*65793)
          j=1+i/64
          if(mod(i,2*j)<j)call box(x+2+i,y+105,1,24,milk)
       enddo
       call disk(x+130,y+55,39,ink);call disk(x+130,y+55,37,paper)
       call box(x+99,y+48,62,14,ink);call center(x+130,y+52,'PC-66',1,milk)
       call box(x+2+mod(t*2,250),y+133,6,11,orange)
       return
    endif
    call panel_box(x+5,y+5,133,80,blue,slate,ink)
    call box(x+9,y+10,125,60,deep)
    do i=0,1
       u=x+41+i*60
       call reel(u,y+38,24,t,1-2*i,frost,steelc,deep)
       call line(u-22,y+47,u-12,y+66,frost)
       call line(u+22,y+47,u+12,y+66,frost)
    enddo
    call leds(x+14,y+75,22,t,mint)
    call panel_box(x+144,y+5,111,80,steelc,blue,slate)
    call scope(x+150,y+12,55,34,t,mint,ink)
    call box(x+210,y+12,39,34,ink)
    a=mod(t/10,100)
    do i=0,1
       z=digits(merge(a/10,mod(a,10),i==0));u=x+215+16*i
       do j=0,2
          call box(u,y+17+j*11,12,2,merge(peach,brown,btest(z,hor(j))))
       enddo
       do j=0,1
          call box(u+11,y+19+j*11,2,9,merge(orange,brown,btest(z,1+j)))
          call box(u-1,y+19+j*11,2,9,merge(orange,brown,btest(z,5-j)))
       enddo
    enddo
    do i=0,6
       u=x+154+i*15;tone=merge(lemon,slate,btest(a,6-i))
       call disk(u,y+55,5,ink);call disk(u,y+55,3,tone)
       call box(u,y+60,1,6+i,tone);call box(u,y+66+i,12,1,tone)
    enddo
    call platform(x+2,y+117,256,1)
    call valve(x+130,y+101)
    u=mod(t*2,416);v=x+26+min(u,416-u);b=abs(v-x-130)
    h=0
    if(b<50)h=(2500-b*b)/75
    call bot(v,y+117-h,1,merge(1,-1,u<208),merge(2,1,h>0),t/4,ice)
    do i=0,41
       j=1+mod(i+t/5,len(scroll))
       call stamp(x+4+6*i,y+135,scroll(j:j),1,peach)
    enddo
  end subroutine
