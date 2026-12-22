! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine music_screen
    integer j,ids(5)
    character(12),parameter :: tabs(5)=[character(12)::'ON AIR','ROOMS','MIXER','WALK FLOOR','GUIDE']
    if(view==studio_mix)then
       call sound_panel;return
    else if(view==smf_view)then
       call compiler_panel;return
    endif
    call nameplate('THE MUSIC HALL')
    ids=[2001,2002,2003,2033,2034]
    do j=1,5
       call keycap(ids(j),19+95*(j-1),45,93,tabs(j),merge(mint,blue,hall_page==j),hgt=19)
    enddo
    select case(hall_page)
    case(1)
       call stage_panel
    case(2)
       call rooms_panel
    case(3)
       call fader_panel
    case(4)
       call walk_panel
    case(5)
       call name_music
    case(6)
       call music_credits
    end select
    if(hall_status/='')then
       call center(256,260,hall_status,1,peach)
    else
       call footer('SIGNALS PLAY THE NOTES / OPEN AN EDITABLE COPY TO REWIRE')
    endif
  end subroutine
  subroutine sound_scope(x,y)
    integer x,y,j,z,t
    call panel_box(x,y,126,51,blue,ink,ink)
    do j=1,7
       call box(x+6+j*14,y+3,1,44,deep)
    enddo
    do j=1,3
       call box(x+4,y+4+j*10,118,1,slate)
    enddo
    z=y+25
    do j=1,112
       t=y+25-nint(21.*min(1.,max(-1.,monitor_samples(j)*3)))
       call line(x+5+j,z,x+6+j,t,mint);z=t
    enddo
  end subroutine
  subroutine stage_panel
    integer i,j,k,n,u,l,t,d,pos,src,v,c
    character(34) lbl
    call stamp(21,74,short(score%info%name,24),2,milk)
    call stamp(22,96,trim(venue_name(venue))//' / '//num(ensemble%n)//' MACHINES / '//num(ensemble%m)//' WIRES',1,frost)
    call sound_scope(361,69)
    if(house_choice==2)then
       call stamp(22,111,'PACHELBEL / MUTOPIA 2047 / CC BY 4.0 / SEE GUIDE',1,peach)
    else
       call stamp(22,111,short(score%info%note,54),1,peach)
    endif
    call panel_box(19,128,474,77,steelc,slate,ink)
    call stud(26,134,steelc);call stud(485,198,steelc)
    n=0;src=0;v=0
    if(allocated(orchestration%instruments))n=size(orchestration%instruments)
    if(n>0)then
       v=orchestration%instruments(desk_row)
       do i=1,ensemble%m
          if(orchestration%b(i)/=v)cycle
          j=orchestration%a(i)
          if(any(ensemble%c(j)%k==[g_reader,g_tread]))then
             src=j;exit
          endif
       enddo
       lbl=num(desk_row)//' OF '//num(n)//'  /  '//voice_name(knob(ensemble%c(v),1)+1)
       if(house_choice==2)lbl=num(desk_row)//' / '//trim(score%notes(desk_row)%name)//' / STRINGS'
       call stamp(247,138,lbl,1,milk)
       do j=1,12
          t=merge(mint,blue,btest(stage_bits(v),j-1))
          call lamp(253+(j-1)*15,161,t)
          if(btest(stage_bits(v),j-1))call box(251+(j-1)*15,169,5,1,ice)
       enddo
       call stamp(439,157,'GATES',1,frost)
       call keycap(2016,247,178,25,'<',teal,hgt=19)
       call keycap(2017,275,178,25,'>',teal,hgt=19)
       call keycap(2018,304,178,81,merge('SOLO ON','SOLO   ',desk_solo==v),merge(gold,blue,desk_solo==v),hgt=19)
       call keycap(2019,389,178,82,merge('MUTED','MUTE ',desk_mute==v),merge(orange,blue,desk_mute==v),hgt=19)
    else
       call stamp(251,151,'NO SYNTH RACK / SEE OUTPUTS',1,milk)
       call stamp(251,170,'ADD A SWITCH AND A SYNTH',1,mint)
    endif
    if(src>0)then
       associate(b=>folios%bin(3*src-1))
         pos=position_of(stage_bits(src));u=max(1,min(columns_of(b)-37,pos-16))
         t=channels(ensemble%c(src)%k)
         call soft(36,138,199,47,paper)
         do i=0,37
            if(i+u==pos)call box(39+5*i,138,5,47,orange)
            if(i+u>columns_of(b))exit
            l=holes(b,1,i+u)
            do j=1,t
               c=merge(ink,sand,btest(l,j-1))
               if(btest(l,j-1))then
                  call box(40+5*i,140+3*j,3,2,c)
               else
                  call dot(41+5*i,141+3*j,c)
               endif
            enddo
            if(t==8)call box(40+i*5,176,2,2,brown)
         enddo
         lbl='EMPTY HEAD'
         if(b%n>0)lbl='COL '//num(pos)//' / '//num(columns_of(b))//'   QUEUE '//num(folios%bin(3*src-2)%n)
         call stamp(37,191,lbl,1,ice)
       end associate
    else
       call stamp(42,149,'DIRECT LOGIC INPUTS',1,mint)
       call stamp(42,168,'WALK THE FLOOR TO OPERATE',1,paper)
    endif
    call keycap(2014,19,213,73,merge('RESUME','PAUSE ',cue_pause),teal,hgt=25)
    call keycap(2015,95,213,70,'RESTART',blue,hgt=25)
    call keycap(2009,168,213,167,merge('COPY TO CLIPBOARD','EDIT A COPY      ',hall_from==workbench),orange,hgt=25)
    call keycap(2027,338,213,155,'IMPORT MIDI',gold,hgt=25)
    if(mute==1.or.levels(1)==0)call stamp(219,19,'SOUND OFF / MIXER',1,rust)
    if(score_bus%over>0)call stamp(216,19,'VOICE LIMIT',1,rust)
  end subroutine
  subroutine rooms_panel
    character(24) label_now
    call stamp(22,75,'PLAY THIS ROOM DURING',1,mint)
    call keycap(2004,266,70,29,'<',blue,hgt=18)
    call center(375,76,venue_name(venue),1,milk)
    call keycap(2005,461,70,29,'>',blue,hgt=18)
    call panel_box(20,94,472,58,steelc,slate,ink)
    call keycap(2006,29,104,31,'<',teal,hgt=34)
    call keycap(2007,452,104,31,'>',teal,hgt=34)
    call center(255,102,short(score%info%name,27),2,lemon)
    call center(255,128,short(score%info%note,58),1,milk)
    label_now=merge('ON AIR','TRYING',listen_choice<0)
    call keycap(2008,20,159,129,'USE HERE',mint,'KEEP THE PREVIEW FOR THIS CONTEXT',22)
    call keycap(2013,153,159,150,'PERSONAL COPY',blue,'PREVIEW THE LAST BOARD ASSIGNED HERE',22)
    if(hall_from==workbench)then
       call keycap(2012,307,159,185,'USE CURRENT BOARD',orange,'SAVE A COPY OF THE EDITOR BOARD HERE',22)
    else
       call keycap(2009,307,159,185,'EDIT A COPY',orange,hgt=22)
    endif
    call stamp(21,190,trim(label_now)//' / CHANGE CONTEXT ABOVE OR PREVIEW WITH THE LOWER ARROWS',1,frost)
    call keycap(2010,20,210,147,'RESTORE ROOM',blue,hgt=25)
    call keycap(2011,170,210,147,'RESTORE ALL',rust,hgt=25)
    call keycap(2027,320,210,172,'IMPORT MIDI',gold,hgt=25)
  end subroutine
  subroutine fader_panel
    integer j,x,y,i
    character(17),parameter :: names(3)=[character(17)::'BACKGROUND MUSIC','GAME EFFECTS','LOCAL MACHINES']
    call keycap(2026,21,73,132,merge('SOUND ON ','SOUND OFF',mute==0),merge(mint,orange,mute==0),hgt=20)
    call keycap(2035,157,73,160,merge('MUSIC ON ','MUSIC OFF',levels(1)>0),teal,hgt=20)
    call stamp(348,81,'STEREO   /   48 KHZ',1,paper)
    do i=1,3
       y=99+(i-1)*33
       call stamp(24,y+8,names(i),1,milk)
       call keycap(2018+2*i,142,y,25,'-',blue,hgt=23)
       call keycap(2019+2*i,455,y,25,'+',blue,hgt=23)
       call box(176,y+2,221,18,ink)
       do j=1,20
          call box(178+11*(j-1),y+4,9,14,merge(merge(mint,gold,j<17),slate,j*5<=levels(i)))
       enddo
       call stamp(412,y+8,num(levels(i))//'%',1,ice)
    enddo
    do i=1,2
       call stamp(24,199+13*i,merge('L','R',i==1),1,frost)
       do j=1,44
          call box(40+7*j,199+13*i,5,8,merge(merge(mint,orange,j<36),slate,44*activity(i)>=j))
       enddo
    enddo
    call stamp(378,217,num(score_bus%active+live_bus%active)//' ACTIVE NOTES',1,peach)
  end subroutine
  subroutine walk_panel
    integer i,j,k,x,u,t,n
    if(ensemble%n==0)return
    k=visitor+1
    call stamp(23,74,'AISLE '//num(k)//' OF '//num(ensemble%n)//'    '//device(ensemble%c(k)%k),1,mint)
    call stamp(306,74,'X '//num(ensemble%c(k)%x)//'  Y '//num(ensemble%c(k)%y),1,frost)
    call box(20,89,471,85,ink)
    do j=-2,2
       i=k+j
       if(i<1.or.i>ensemble%n)cycle
       x=256+j*94
       call panel_box(x-43,92,86,77,steelc,deep,ink)
       call center(x,98,device(ensemble%c(i)%k),1,paper)
       n=int(ibits(stage_bits(i),0,12))
       if(ensemble%c(i)%k==g_clock)n=iand(n,1)
       call draw_chip(ensemble%c(i),x,130,37,n,.true.)
       do u=1,12
          t=merge(mint,blue,btest(n,u-1))
          call box(x-35+(u-1)*6,155,4,5,t)
       enddo
    enddo
    call box(20,190,471,2,sand);call box(20,192,471,3,brown)
    call bot(256+walk_offset,190,2,visitor_face,merge(1,0,walk_offset/=0),clock60,mint)
    call keycap(2030,20,207,96,'< WALK',teal,hgt=25)
    call keycap(2032,120,207,268,'OPERATE / FOLLOW WIRE / SOLO',gold,hgt=25)
    call keycap(2031,392,207,99,'WALK >',teal,hgt=25)
  end subroutine
  subroutine name_music
    integer i
    character(70),parameter :: help(8)=[character(70)::&
      '01   ROOMS / TRY CALL BELL. EDIT A COPY. RUN AND CLICK THE SWITCH.',&
      '02   OUTPUTS / SYNTH RACK. WIRE A SWITCH TO PIN 1. HIGH PLAYS.',&
      '03   SELECT THE SYNTH. SOUND CHANGES THE WAVE AND ENVELOPE.',&
      '04   SET READ AS TO SCALE. A HOLE IS A NOTE. TWO MAKE A CHORD.',&
      '05   CLOCK TO STEP. SET THE READER TO CYCLE. PUNCH THE HEAD.',&
      '06   FOR BINARY CARDS SEE THE MUSIC MANUAL. PIN 8 IS THE GATE.',&
      '07   WORKBENCH / MUSIC HALL / ROOMS / USE CURRENT BOARD.',&
      '08   MIDI BUILDS REAL WIRED READERS. THE FILE IS THEN RELEASED.']
    do i=1,8
       call stamp(24,57+17*i,help(i),1,milk)
    enddo
    call keycap(2036,21,213,470,'MUSIC CREDITS AND ACKNOWLEDGEMENTS',gold,hgt=23)
  end subroutine
  subroutine music_credits
    call stamp(22,79,'ON THE TITLE SCREEN',1,mint)
    call stamp(22,95,'ERIK SATIE / GYMNOPEDIE NO. 1',1,milk)
    call stamp(22,109,'NEW ELECTRONIC MINIATURE AFTER THE 1888 SCORE',1,frost)
    call stamp(22,133,'IN THE CAMPAIGN',1,mint)
    call stamp(22,149,'JOHANN PACHELBEL / CANON PER 3 VIOLINI E BASSO',1,milk)
    call stamp(22,163,'MICHAEL FISCHER V. MOLLARD / MUTOPIA-2015/09/02-2047',1,ice)
    call stamp(22,177,'CC BY 4.0 / ADAPTED FOR 180 CARDS / 56.25 BPM',1,frost)
    call stamp(22,191,'SEE THIRD-PARTY.MD FOR THE SOURCE AND LICENCE',1,frost)
    call keycap(2034,22,214,464,'RETURN TO GUIDE',gold,hgt=22)
  end subroutine
  subroutine sound_panel
    integer i,x,y,v,j
    character(18) value
    character(10),parameter:: modes(0:3)=[character(10)::'CHROMATIC','SCALE','CARD CODE','TAPE CODE']
    character(2),parameter::notes(12)=[character(2)::'C','C#','D','D#','E','F','F#','G','G#','A','A#','B']
    call nameplate(synth_name)
    associate(p=>voice_edit)
      call stamp(22,47,voice_name(knob(p,1)+1),2,mint)
      call stamp(253,51,'STEREO / 12 INPUTS / 48 KHZ',1,frost)
      do i=1,16
         x=19+240*((i-1)/8);y=69+19*mod(i-1,8)
         v=knob(p,i);value=num(v)
         select case(i)
         case(1)
            value=voice_name(v+1)
         case(2)
            value=trim(notes(1+mod(v,12)))//num(v/12-1)//' / '//num(v)
         case(3)
            value=modes(v)
         case(4)
            value=shapes(v)
         case(8)
            value=num(v-16)
         end select
         call stamp(x,y+5,sound_dial(i),1,ice)
         call keycap(2038+2*i,x+80,y,19,'<',blue)
         call center(x+155,y+5,value,1,milk)
         call keycap(2039+2*i,x+210,y,19,'>',teal)
      enddo
      do j=1,12
         v=knob(p,2)+j-1
         call keycap(2071+j,20+39*(j-1),225,36,notes(1+mod(v,12)),&
              merge(orange,merge(paper,slate,len_trim(notes(1+mod(v,12)))==1),audition>0.and.j==audition_key),hgt=18)
      enddo
    end associate
    if(music_chip==0)then
       call footer('AUDITION A NOTE / BACK KEEPS THIS PART AND RETURNS TO MIDI')
    else
       call footer('AUDITION A CHROMATIC NOTE / RETURN TO THE BOARD TO WIRE IT')
    endif
  end subroutine
  subroutine compiler_panel
    integer j,x,y,i,m
    character(20) value(8)
    character(12),parameter :: heading(8)=[character(12)::'TRACK','CHANNEL','EDIT PART','TRANSPOSE',&
       'TICKS / STEP','SPEED %','PAPER','AT END']
    call nameplate('MIDI TO PAPER')
    associate(s=>draft_midi,o=>import_choices,c=>report_midi)
      value(1:3)=[character(20)::'ALL','ALL','AUTO']
      if(o%part>0)value(1)=num(o%part)//' '//s%names(o%part)
      if(o%channel>0)value(2)=num(o%channel)//' PROG '//num(s%program(o%channel))
      associate(m=>s%desk(music_section))
        value(3)=num(music_section)//'/'//num(s%seats)//' '//voice_name(knob(m%sound,1)+1)
        call stamp(22,239,'T'//num(m%track)//' '//short(s%names(m%track),12)//' CH'//num(m%channel)//&
            ' P'//num(m%program)//'  SUGGEST '//voice_name(m%suggest),1,ice)
      end associate
      value(4)=num(o%transpose);value(5)=num(o%period);value(6)=num(o%speed)
      value(7)=merge('TAPE ','CARDS',o%strip);value(8)=merge('CYCLE','STOP ',o%cycle)
      call stamp(22,48,num(s%tracks)//' TRACKS    '//num(s%ppq)//' PPQ    '//num(s%tempo)//' BPM     '//&
         num(s%meter(1))//'/'//num(s%meter(2))//'     '//num(s%duration/1000)//' SEC',1,mint)
      do i=1,8
         x=20+239*((i-1)/4);y=63+21*mod(i-1,4)
         call stamp(x,y+5,heading(i),1,frost)
         call keycap(2098+i*2,x+74,y,17,'<',teal,hgt=18)
         call center(x+149,y+5,short(value(i),18),1,milk)
         call keycap(2099+i*2,x+210,y,17,'>',blue,hgt=18)
      enddo
      call soft(20,149,471,59,slate)
      if(c%issue/='')then
         call stamp(28,162,c%issue,1,peach)
      else
         call stamp(28,157,num(c%n)//' NOTES   RANGE '//num(c%lo)//'-'//num(c%hi)//'    PEAK '//num(c%peak)//&
              '    READERS '//num(c%lanes),1,milk)
         call stamp(28,173,num(1+3*c%lanes)//' MACHINES   '//num(c%lanes*merge(10,14,o%strip))//' WIRES    '//&
            num(c%lanes*merge(c%width,c%width/80,o%strip))//merge(' FRAMES',' CARDS ',o%strip),1,mint)
         call stamp(28,189,'ROUNDED '//num(c%moved)//'   CLAMPED '//num(c%clamped)//'   END FIXES '//num(s%repairs),1,frost)
      endif
      call stamp(22,211,'OMIT '//num(s%bends)//' BENDS / '//num(s%missed)//' OTHER',1,peach)
      call stamp(22,224,merge('TAPE / FIXED VOLUME','CARD / 8 DYNAMICS  ',o%strip),1,ice)
      if(c%peak>voice_limit)call stamp(385,239,'VOICE LIMIT 128',1,orange)
      call keycap(2117,185,211,107,'VOICE SETTINGS',mint,hgt=24)
      call keycap(2116,314,210,177,merge('CONFIRM BUILD','BUILD MACHINE',warning_key>0),orange,hgt=27)
    end associate
    call footer('BUILD CREATES EDITABLE PAPER AND WIRES / BACK CANCELS')
  end subroutine
