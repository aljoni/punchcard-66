! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Construction tools. The products are standard equipment and ordinary stock.
module music_press
  use projects
  implicit none
  integer,parameter :: room_count=8
  character(24),parameter :: programmes(room_count)=[character(24)::'GYMNOPEDIE NO. 1','CANON IN D','CARD CAROUSEL',&
       'NIGHT PLATFORM','THE DRUM LINE','CALL BELL','OCTAVE KEYS','SIGNAL GARDEN']
  character(56),parameter :: programme_notes(room_count)=[character(56)::'ERIK SATIE  /  1888     FELT PIANO AND BREATH FLUTE',&
       'JOHANN PACHELBEL     THREE ENTRIES OVER A GROUND BASS',&
       'ONE HOLE PER KEY. TWO HOLES MAKE A CHORD.',&
       'THREE TAPE LOOPS SHARE THE SAME CLOCK.',&
       'KICK, SNARE AND HAT ON THREE INDEPENDENT READERS.',&
       'RUN AND CLICK THE SWITCH. TRY CHANGING THE WAVE.',&
       'PLAY THE EIGHT BUTTONS. THE NOTES SHARE ONE SYNTH.',&
       'WATCH THE SAME EIGHT CONTACTS DRIVE NOTES AND LIGHTS.']
contains
  subroutine score_start(b,name,period,lanes)
    type(layout),intent(out)::b
    character(*) name
    integer period,lanes
    b%info%name=name;b%info%tags='MUSIC HALL'
    b%info%note='THE CLOCK STEPS EACH READER. SELECT THE SYNTH AND OPEN SOUND.'
    b%wiring%bench=.true.;b%wiring%wide=.true.
    call put_chip(b%wiring,g_clock,2,5,period,1,1)
    allocate(b%notes(lanes))
  end subroutine
  ! Binary head. Contacts 1-7 = pitch, 8 = gate, 9-11 = dynamics,
  ! 12 alternates at a new strike. With tapes the 8 pins stand alone.
  integer function code_for(note,force,token)
    integer note,force,token
    code_for=128+note+256*min(7,max(0,force/16))+2048*mod(token,2)
  end function
  subroutine punch_line(b,lane,holes_in,model,mode,key0,pan,cycling,strip,name)
    type(layout) b
    integer lane,holes_in(:),model,mode,key0,pan
    logical cycling,strip
    character(*) name
    type(bundle) lead_card,tray
    integer x,y,i,h,v,n,read_no,colour,light
    x=7+mod((lane-1)/4,4)*21
    y=5+mod(lane-1,4)*3+(lane-1)/16*14
    colour=mod(lane-1,4)+1
    associate(r=>b%wiring)
      call put_chip(r,merge(g_tread,g_reader,strip),x,y,duty=merge(3,2,cycling))
      read_no=r%n
      call connect(r,1,read_no,1,1,1,1)
      call put_chip(r,g_voice,x+10,y)
      v=r%n
      call set_patch(r%c(v),model,key0,mode)
      call set_knob(r%c(v),8,pan)
      b%notes(lane)=landmark(x+10,y,x+10,y,r%c(v)%id,name)
      do i=1,merge(8,12,strip)
         call connect(r,read_no,v,i,colour,i,mod(i,2))
      enddo
      call put_chip(r,g_lamp,x+14,y)
      light=r%n
      call connect(r,read_no,light,1,colour,merge(8,1,mode>=2))
      if(strip)then
         lead_card=blank_pack(merge(loops,reels,cycling),size(holes_in))
         do i=1,size(holes_in)
            call imprint(lead_card,1,i,holes_in(i))
         enddo
      else
         n=(size(holes_in)-1)/80
         lead_card=blank_pack(card_form,1)
         if(n>0)tray=blank_pack(card_form,n)
         do i=1,size(holes_in)
            h=mod(i-1,80)+1
            if(i<=80)then
               call imprint(lead_card,1,h,holes_in(i))
            else
               call imprint(tray,(i-1)/80,h,holes_in(i))
            endif
         enddo
         if(n>0)then
            tray%title=name
            call seed_stock(r,r%c(read_no)%id,1,tray)
         endif
      endif
      lead_card%title=name
      call seed_stock(r,r%c(read_no)%id,2,lead_card)
    end associate
  end subroutine
  subroutine factory_room(b,id)
    type(layout),intent(out)::b
    integer id,i,j,t,k,a(320)
    include 'canon.inc'
    integer,parameter :: melody(20)=[78,81,79,78,73,71,73,74,69,66,69,71,73,74,76,73,71,69,73,74]
    integer,parameter :: where_at(20)=[53,57,61,65,69,73,77,81,85,113,117,121,125,129,133,137,149,153,157,161]
    integer,parameter :: lengths(20)=[4,4,4,4,4,4,4,4,23,4,4,4,4,4,4,10,4,4,4,19]
    integer,parameter :: voicing(3,2)=reshape([59,62,66,57,61,66],[3,2])
    integer,parameter :: models(4)=[2,6,8,12]
    integer,parameter :: pan(4)=[10,22,15,16],shade(4)=[7,6,5,3],pair(4)=[2,3,1,2]
    integer,parameter :: rise(4)=[5,6,7,8],sway(4)=[4,3,2,2],level(4)=[21,20,20,26]
    character(16),parameter :: seats(4)=[character(16)::'VIOLIN I','VIOLIN II','VIOLIN III','CELLO']
    integer,parameter :: falls(16)=[0,4,2,5,4,7,3,4,2,0,3,5,4,3,1,0]
    character(24) caption_line
    associate(r=>b%wiring)
      select case(id)
      case(1)
         ! Twenty bars in 3/4. Four columns to the beat, three cards.
         call score_start(b,programmes(id),15,5)
         do j=1,5
            a=0
            do i=1,20
               t=(i-1)*12+1;k=1+mod(i-1,2)
               if(j==1)a(t:t+8)=code_for(merge(43,38,k==1),77,i)
               if(j>=2.and.j<=4)a(t+4:t+10)=code_for(voicing(j-1,k),merge(54,69,j==4),i)
            enddo
            if(j==5)then
               do i=1,size(melody)
                  t=where_at(i);a(t:t+lengths(i)-1)=code_for(melody(i),merge(75,93,i>9),i)
               enddo
               a(185:192)=code_for(73,76,1);a(193:200)=code_for(71,64,0)
               a(201:207)=code_for(69,65,1);a(209:227)=code_for(66,66,0)
            endif
            k=merge(8,1,j==5)
            caption_line=trim(voice_name(k))//' '//num(j)
            call punch_line(b,j,a(:240),k,2,60,merge(16,8+3*j,j==1),.true.,.false.,caption_line)
         enddo
      case(2)
         call score_start(b,programmes(id),4,4)
         do j=1,4
            call punch_line(b,j,canon(:,j),6,2,60,pan(j),.true.,.false.,seats(j))
            associate(p=>r%c(r%n-1))
              call set_knob(p,5,shade(j));call set_knob(p,6,pair(j))
              call set_knob(p,7,level(j));call set_knob(p,10,sway(j))
              call set_knob(p,13,rise(j));call set_knob(p,16,8+j)
              if(j==4)call set_knob(p,15,26)
            end associate
         enddo
      case(3,8)
         call score_start(b,programmes(id),10,1)
         a=0
         do i=0,39
            a(1+2*i)=2**falls(mod(i,16)+1)
            if(mod(i,4)==0)a(1+2*i)=ior(a(1+2*i),17)
         enddo
         call punch_line(b,1,a(:80),4,1,60,16,.true.,.false.,'MUSIC BOX')
         do i=1,8
            call put_chip(r,g_lamp,i*2+4,10);call connect(r,2,r%n,1,1+mod(i,4),i)
         enddo
         if(id==8)then
            call put_chip(r,g_count,4,13,3);call connect(r,1,r%n)
            do i=1,3
               call put_chip(r,g_panel,6+4*i,13);call connect(r,13,r%n,i,3,i)
            enddo
         endif
      case(4,5)
         call score_start(b,programmes(id),8,3)
         do j=1,3
            a=0
            do i=0,31
               t=i*2+1
               if(id==4)then
                  a(t)=2**falls(1+mod(i+j*4,16))
                  if(j==2.and.mod(i,4)/=0)a(t)=0
                  if(j==3.and.mod(i,2)/=0)a(t)=0
               else
                  if(j==1.and.(mod(i,4)==0.or.mod(i,16)==11))a(t)=1
                  if(j==2.and.mod(i,8)==4)a(t)=1
                  if(j==3.and.mod(i,2)==1)a(t)=1
               endif
            enddo
            k=merge(13+j,models(mod(j*2,4)+1),id==5)
            if(id==4.and.j==2)k=12
            if(id==4.and.j==3)k=7
            call punch_line(b,j,a(:64),k,1,merge(36,60,j==2),10+3*j,.true.,.true.,voice_name(k))
         enddo
      case(6,7)
         r%bench=.true.;r%wide=.true.
         call put_chip(r,g_voice,21,8)
         call set_patch(r%c(1),merge(3,2,id==6),60,1)
         do i=1,merge(1,8,id==6)
            call put_chip(r,merge(g_key,g_button,id==6),5+mod(i-1,4)*3,7+(i-1)/4*4)
            call connect(r,r%n,1,i,1+mod(i-1,4))
         enddo
      end select
    end associate
    b%info%name=programmes(id);b%info%author='UNIT 06'
    b%info%note=programme_notes(id);b%info%tags='MUSIC HALL'
    if(id==2)then
       b%info%note='M. FISCHER V. MOLLARD / MUTOPIA 2047 / CC BY 4.0 / CARDS'
       b%info%tags='CC BY 4.0'
    endif
  end subroutine
end module
