! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine compiler_panel
    integer j
    character(10),parameter:: tabs(3)=[character(10)::'PARTS','INSTRUMENT','MACHINE']
    call nameplate('MIDI IMPORT STUDIO')
    do j=1,3
       call keycap(2199+j,18+(j-1)*85,45,82,tabs(j),merge(mint,blue,j==studio_page),hgt=19)
    enddo
    call keycap(2205,273,45,103,'MIXING DESK',gold,'BALANCE RACKS AND SET THE MASTER LEVEL',19)
    call keycap(2116,379,45,115,merge('CONFIRM BUILD','BUILD MACHINE',warning_key>0),orange,&
         'PRESS CARDS AND CONSTRUCT AN EDITABLE MACHINE',19)
    select case(studio_page)
    case(1)
       call part_table
    case(2)
       call timbre_panel
    case(3)
       call machine_bill
    end select
    call tape_counter
    call keycap(2210,18,221,56,merge('PAUSE','PLAY ',rolling),mint,'SPACE / PLAY OR HOLD THE TRANSPORT',21)
    call keycap(2211,77,221,43,'STOP',rust,'STOP AND DISARM THE INDIVIDUAL PREVIEW',21)
    call keycap(2212,123,221,57,'RESTART',blue,'START AGAIN FROM ZERO OR THE LOOP IN POINT',21)
    call keycap(2213,183,221,31,'-1S',blue,'BACK ONE SECOND / HOLD SHIFT FOR A SINGLE TICK',21)
    call keycap(2214,217,221,31,'+1S',blue,'FORWARD ONE SECOND / HOLD SHIFT FOR A SINGLE TICK',21)
    call keycap(2215,251,221,32,'IN',teal,'MARK THE START OF THE PREVIEW LOOP',21)
    call keycap(2216,286,221,36,'OUT',teal,'MARK THE END OF THE PREVIEW LOOP',21)
    call keycap(2217,325,221,50,'LOOP',merge(orange,blue,punch_loop),'REPEAT THE MARKED INTERVAL IN PREVIEW ONLY',21)
    call keycap(2218,378,221,116,merge('HEAR ALL','HEAR ONE',take_only/=0),merge(gold,teal,take_only/=0),&
         'PREVIEW THE SELECTED PART ALONE / DOES NOT CHANGE THE BUILD',21)
    if(report_midi%issue/='')then
       call stamp(22,259,report_midi%issue,1,peach)
    else if(mute/=0.or.levels(3)==0)then
       call stamp(22,259,'SOUND OFF / CHECK MUSIC HALL MIXER AND LOCAL MACHINES',1,gold)
    else if(rehearsal%over>0)then
       call stamp(22,259,'VOICE LIMIT / DROP PARTS OR SHORTEN SUSTAIN',1,gold)
    else if(studio_page/=3.and..not.rolling.and.take_only==0)then
       call footer(trim(timing_name(import_choices%timing))//'   '//num(import_choices%period)//&
            ' TICKS / COL    MACHINE FOR TIMING AND STOCK')
    else if(take_only>0)then
       call footer('PREVIEWING ONLY PART '//num(take_only)//' / HEAR ALL RETURNS TO THE MIX')
    else
       call footer('SPACE PLAY   /   CLICK THE TIME STRIP TO SEEK   /   MUTE AND SOLO ARE SAVED')
    endif
  end subroutine
  function source_tone(part) result(label)
    integer part
    character(15) label
    ! Compact dial legends in General MIDI programme order.
    character(10),parameter :: timbres(128)=[character(10)::&
         'GRAND','BRIGHT PNO','ELEC GRAND','HONKY TONK','E PIANO 1','E PIANO 2','HARPSICH','CLAVI',&
         'CELESTA','GLOCK','MUSIC BOX','VIBES','MARIMBA','XYLOPHONE','TUBE BELLS','DULCIMER',&
         'DRAWBARS','PERC ORGAN','ROCK ORGAN','CHURCH ORG','REED ORGAN','ACCORDION','HARMONICA','TANGO ACC',&
         'NYLON GTR','STEEL GTR','JAZZ GTR','CLEAN GTR','MUTED GTR','OVERDRIVE','DIST GTR','HARMONICS',&
         'AC BASS','FINGER BSS','PICK BASS','FRETLESS','SLAP 1','SLAP 2','SYN BASS 1','SYN BASS 2',&
         'VIOLIN','VIOLA','CELLO','CONTRABASS','TREMOLO','PIZZICATO','HARP','TIMPANI',&
         'STRINGS 1','STRINGS 2','SYN STR 1','SYN STR 2','CHOIR AH','VOICE OH','SYN VOICE','ORCH HIT',&
         'TRUMPET','TROMBONE','TUBA','MUTED TPT','HORN','BRASS','SYN BRASS1','SYN BRASS2',&
         'SOP SAX','ALTO SAX','TENOR SAX','BARI SAX','OBOE','ENG HORN','BASSOON','CLARINET',&
         'PICCOLO','FLUTE','RECORDER','PAN FLUTE','BOTTLE','SHAKUHACHI','WHISTLE','OCARINA',&
         'SQUARE','SAW','CALLIOPE','CHIFF','CHARANG','VOICE LEAD','FIFTHS','BASS LEAD',&
         'NEW AGE','WARM PAD','POLYSYNTH','CHOIR PAD','BOWED PAD','METAL PAD','HALO PAD','SWEEP PAD',&
         'RAIN','SOUNDTRACK','CRYSTAL','ATMOSPHERE','BRIGHT','GOBLINS','ECHOES','SCI FI',&
         'SITAR','BANJO','SHAMISEN','KOTO','KALIMBA','BAGPIPE','FIDDLE','SHANAI',&
         'TINKLE','AGOGO','STEEL DRUM','WOODBLOCK','TAIKO','TOM','SYN DRUM','REV CYMBAL',&
         'FRET NOISE','BREATH','SEASHORE','BIRDS','PHONE','HELICOPTER','APPLAUSE','GUNSHOT']
    associate(m=>draft_midi%desk(part))
      label=num(m%program)//' '//timbres(m%program)
      if(m%channel==10)label='KIT '//voice_name(m%suggest)
    end associate
  end function
  subroutine part_table
    integer i,j,y,a,b
    character(24) nm
    call stamp(22,70,'TRACK / CHANNEL     PROGRAMME       NOTES  RANGE      INCLUDE   MUTE    SOLO',1,frost)
    a=1+4*((music_section-1)/4)
    do i=0,3
       j=a+i;y=81+20*i
       call soft(18,y,476,19,slate)
       if(j>draft_midi%seats)cycle
       associate(m=>draft_midi%desk(j),p=>draft_midi%desk(j)%sound)
         nm=draft_midi%names(m%track)
         if(nm=='')nm='TRACK '//num(m%track)
         call keycap(2230+i,18,y,120,trim(short(nm,12))//' / '//num(m%channel),merge(mint,blue,j==music_section),&
              'SELECT T'//num(m%track)//'  '//trim(nm)//'  CHANNEL '//num(m%channel),19)
         call stamp(144,y+5,source_tone(j),1,merge(gold,paper,m%channel==10))
         call stamp(239,y+5,num(m%hits),1,milk)
         call stamp(281,y+5,num(m%low)//'-'//num(m%high),1,frost)
         b=min(12,nint(18*sqrt(strip_peak(j))))
         call box(333,y+3,6,12,ink)
         if(b>0)call box(333,y+15-b,6,b,mint)
         call keycap(2234+i,345,y,53,merge('ON ','OFF',m%enabled),merge(teal,slate,m%enabled),&
              'OFF LEAVES THIS PART OUT OF THE MACHINE',19)
         call keycap(2238+i,401,y,44,'MUTE',merge(orange,blue,btest(p%initial,mute_bit)),'KEEP THE RACK BUT SILENCE IT',19)
         call keycap(2242+i,448,y,46,'SOLO',merge(gold,blue,btest(p%initial,solo_bit)),'LISTEN ONLY TO SOLO RACKS',19)
       end associate
    enddo
    call keycap(2203,18,163,44,'ALL',teal,'ENABLE EVERY PART AND REMOVE FILTERS',19)
    call keycap(2204,65,163,46,'NONE',blue,'DISABLE EVERY PART',19)
    call keycap(2104,115,163,24,'<',blue,'PREVIOUS PART',19)
    call center(171,169,num(music_section)//'/'//num(draft_midi%seats),1,milk)
    call keycap(2105,205,163,24,'>',blue,'NEXT PART',19)
    call keycap(2206,232,163,34,'<<',blue,'PREVIOUS FOUR PARTS',19)
    call keycap(2207,269,163,34,'>>',blue,'NEXT FOUR PARTS',19)
    call keycap(2117,306,163,98,'VOICE SETTINGS',teal,'EDIT THE SELECTED SYNTHESISER',19)
    call keycap(2201,407,163,87,'EDIT PART',gold,'ADJUST THIS PART OR TOGGLE ITS WHOLE TRACK',19)
  end subroutine
  subroutine adjustment(id,x,y,w,title_text,value)
    integer id,x,y,w
    character(*) title_text,value
    call keycap(id,x,y,22,'<',blue,'DECREASE OR PREVIOUS '//title_text,18)
    call center(x+w/2,y+5,trim(title_text)//' '//value,1,milk)
    call keycap(id+1,x+w-22,y,22,'>',teal,'INCREASE OR NEXT '//title_text,18)
  end subroutine
  subroutine timbre_panel
    integer i
    character(24) nm
    i=music_section
    associate(m=>draft_midi%desk(i),p=>draft_midi%desk(i)%sound)
      nm=draft_midi%names(m%track)
      call soft(18,68,476,22,slate)
      call stamp(24,75,'T'//num(m%track)//' '//trim(short(nm,21))//'  CH '//num(m%channel)//&
           '  '//trim(source_tone(i))//'  AUTO '//voice_name(m%suggest),1,paper)
      call adjustment(2104,18,94,158,'PART',num(i)//'/'//num(draft_midi%seats))
      call adjustment(2208,182,94,202,'RACK',voice_name(knob(p,1)+1))
      call keycap(2117,390,94,104,'VOICE SETTINGS',gold,hgt=18)
      call adjustment(2220,18,116,154,'LEVEL',num(knob(p,7)))
      call adjustment(2222,178,116,154,'PAN',num(knob(p,8)-16))
      call adjustment(2224,338,116,156,'SHIFT',num(m%offset))
      call keycap(2226,18,139,151,merge('DROP TRACK','ADD TRACK ',m%enabled)//' '//num(m%track),blue,&
           'APPLY THE OPPOSITE OF THIS PART TO ITS WHOLE TRACK',19)
      call keycap(2227,173,139,160,merge('DROP CHANNEL','ADD CHANNEL ',m%enabled)//' '//num(m%channel),blue,&
           'APPLY THE OPPOSITE OF THIS PART TO THIS MIDI CHANNEL',19)
      call keycap(2228,337,139,157,'RESET PART MIX',teal,hgt=19)
      call stamp(22,168,merge('INCLUDED','EXCLUDED',m%enabled)//'   '//num(m%hits)//' NOTES   PITCH '//&
           num(m%low)//'-'//num(m%high)//'   CH 10 USES DRUM GROUPS',1,mint)
    end associate
  end subroutine
  function show_ms(us) result(t)
    integer us,tenths
    character(:),allocatable :: t
    tenths=(us+50)/100
    t=num(tenths/10)//'.'//num(mod(tenths,10))
    if(us>0.and.tenths==0)t='<0.1'
  end function
  subroutine machine_bill
    character(16) track,ch
    character(78) line
    integer n
    character(68),parameter :: hint(4)=[character(68)::&
         'BEST ATTACK AND RELEASE TIMES / SAVE STOCK WHEN TIED',&
         'USE LEAST STOCK / CHECK THE ERRORS BEFORE YOU BUILD',&
         'BEST TIMING / FINEST GRID WHEN TIED',&
         'RECALL YOUR OWN TICKS SETTING / STARTS AT FIVE']
    associate(o=>import_choices,c=>report_midi,s=>draft_midi)
      track='ALL';ch='ALL'
      if(o%part>0)track=num(o%part)
      if(o%channel>0)ch=num(o%channel)
      call adjustment(2100,18,68,151,'TRACK',trim(track))
      call adjustment(2102,175,68,154,'CHANNEL',trim(ch))
      call adjustment(2106,335,68,159,'SHIFT ALL',num(o%transpose))
      call keycap(2108,18,89,22,'<',blue,'MANUAL / ONE FEWER TICK PER COLUMN',18)
      call center(93,94,'TICKS '//num(o%period),1,milk)
      call keycap(2109,147,89,22,'>',teal,'MANUAL / ONE MORE TICK PER COLUMN',18)
      call adjustment(2110,175,89,154,'SPEED',num(o%speed)//'%')
      call keycap(2112,335,89,76,merge('TAPE ','CARDS',o%strip),gold,'SELECT PAPER MEDIUM',18)
      call keycap(2114,415,89,79,merge('CYCLE','STOP ',o%cycle),blue,'AT THE END OF THE MACHINE',18)
      do n=1,4
         call keycap(2119+n,18+(n-1)*96,110,93,timing_name(n),merge(mint,blue,o%timing==n),trim(hint(n)),18)
      enddo
      call keycap(2124,402,110,92,merge('TIMING ','DETAILS',clock_details),teal,'SWITCH BETWEEN TIMING AND MACHINE COSTS',18)
      call panel_box(18,130,476,53,steelc,ink,slate)
      if(c%issue/='')then
         call stamp(25,139,'NO CONTACT SHEET',1,peach)
         call stamp(25,154,c%issue,1,paper)
         call stamp(25,168,'CHANGE THE TRACK FILTER OR RETURN TO PARTS',1,frost)
         return
      endif
      if(clock_details)then
         line=num(c%lanes)//' READERS + '//num(c%lanes)//' RACKS   '//num(c%cables)//' WIRES   '//&
              num(c%breadth)//' X '//num(c%height)//' CELLS'
         call stamp(25,135,line,1,mint)
         line=num(c%n)//' NOTES   '//num(c%moved)//' ROUNDED   '//num(c%clamped)//' CLAMPED   '//num(s%repairs)//' END FIXES'
         call stamp(25,147,line,1,paper)
         line=num(s%bends)//' BENDS / '//num(s%missed)//' OTHER EVENTS IGNORED'
         if(o%strip)line=trim(line)//' / FIXED VELOCITY'
         call stamp(25,159,line,1,peach)
         call stamp(25,171,'SOURCE '//num(s%tempo)//' BPM   '//num(s%ppq)//' PPQ   '//num(s%tempos)//&
              ' TEMPO EVENTS   '//num(s%meter(1))//'/'//num(s%meter(2)),1,frost)
         return
      endif
      call stamp(25,135,'GRID '//show_ms((o%period*1000000+30)/60)//' MS',1,mint)
      call stamp(154,135,'START ERROR   AVG '//show_ms(c%mean_us)//' MS   MAX '//show_ms(c%worst_us)//' MS',1,paper)
      line='RELEASE AVG '//show_ms(c%release_us)//' MS    '//num(c%collapsed)//' MERGED TIMES    '//num(c%stretched)//' STRETCHED'
      call stamp(25,147,line,1,merge(peach,frost,c%collapsed+c%stretched>0))
      line=num(c%width*c%lanes/80)//' CARDS   '//num(c%pad)//' PAD COLS'
      if(o%strip)line=num(c%lanes)//' TAPES X '//num(c%width)//' COLS'
      line=trim(line)//'    '//num(c%bytes)//' BYTES STOCK    PEAK '//num(c%peak)//'/128'
      call stamp(25,159,line,1,merge(orange,milk,c%peak>128))
      if(c%peak>128)then
         line='OVER 128 VOICES / REDUCE PARTS TO AVOID LOST NOTES'
      else if(c%limited>0)then
         line=num(c%limited)//' GRIDS OVER 11 MB OR 256 READERS / TRY FEWER PARTS'
      else if(o%timing==clock_economy.and.(c%worst_us>50000.or.c%stretched>0))then
         line='COARSE TIMING / TRY AUTOMATIC TO KEEP THE RHYTHM'
      else if(o%strip)then
         line='TAPE USES FIXED VELOCITY AND A GAP BETWEEN NOTES'
      else if(c%pad>0)then
         line='WHOLE CARDS ADD '//show_ms(int((1000000_8*c%pad*o%period+30)/60))//' MS AT THE END'
      else
         line='ONE COLUMN MINIMUM PER NOTE / DETAILS FOR THE MACHINE BILL'
      endif
      call stamp(25,171,line,1,gold)
    end associate
  end subroutine
  subroutine tape_counter
    integer i,x,a,b,j,h,t
    character(17) state
    call region(2219,18,184,476,34)
    call soft(18,185,476,33,ink)
    if(key_mode.and.focus==nports)call frame(18,185,476,33,mint)
    if(end_tick==0)return
    t=max(at_tick,seek_tick)
    a=22+int(468_8*mark_in/end_tick);b=22+int(468_8*mark_out/end_tick)
    x=22+int(468_8*t/end_tick)
    h=max(1,maxval(report_midi%attacks))
    do i=1,234
       j=20+i*2
       call box(j,204,1,1,blue)
       if(report_midi%attacks(i)>0)call box(j,205-min(15,2+13*report_midi%attacks(i)/h),1,&
            min(15,2+13*report_midi%attacks(i)/h),merge(mint,steelc,j>=a.and.j<b))
    enddo
    call box(a,188,2,17,gold);call box(b,188,2,17,gold);call box(x,187,2,19,orange)
    state=merge('PLAY','HOLD',rolling)
    if(seek_tick>=0)state='SEEK '//reel_time(at_tick)
    call stamp(23,208,state,1,mint)
    call stamp(125,208,reel_time(t)//'  -'//reel_time(end_tick-t),1,milk)
    call stamp(311,208,'IN '//reel_time(mark_in)//' OUT '//reel_time(mark_out),1,gold)
  end subroutine
  subroutine console_panel
    integer j,i,x,k,b,v,n,hot
    real amp
    type(chip) p
    logical clear
    character(20) label_now
    call nameplate('THE MIXING DESK')
    n=strip_count()
    if(first_strip<1.or.first_strip>n)then
       call footer('NO RACKS / BACK TO RETURN');return
    endif
    p=strip_read(first_strip);clear=btest(p%initial,clear_bit)
    call keycap(2206,18,44,28,'<',blue,'PREVIOUS BANK OF FOUR',18)
    call center(91,49,num(first_strip)//'-'//num(min(n,first_strip+3))//'/'//num(n),1,ice)
    call keycap(2207,137,44,28,'>',blue,'NEXT BANK OF FOUR',18)
    call keycap(2229,170,44,107,merge('CLEAR 1.8  ','VINTAGE 1.7',clear),merge(mint,paper,clear),&
         'SWITCH THE WHOLE MIX BETWEEN ORIGINAL AND CLEAR SOUND',18)
    call keycap(2248,281,44,84,'RESET MIX',rust,'RESET FADERS PAN SOLO AND MUTE / KEEP INSTRUMENTS',18)
    if(view==music_hall)then
       call keycap(2290,369,44,57,merge('PLAY ','PAUSE',cue_pause),teal,hgt=18)
       call keycap(2249,430,44,64,'SAVE MIX',gold,'SAVE AS YOUR ROOM / FACTORY SETTINGS STAY INTACT',18)
       amp=maxval(score_bus%peak);hot=score_bus%clip_hold
    else if(view==smf_view)then
       call keycap(2210,369,44,62,merge('PAUSE','PLAY ',rolling),teal,hgt=18)
       call keycap(2212,434,44,60,'RESTART',gold,hgt=18)
       amp=maxval(rehearsal%peak);hot=rehearsal%clip_hold
    else
       call center(430,49,'BOARD / OFFLINE',1,peach)
       amp=0.;hot=0
    endif
    do i=0,3
       j=first_strip+i;x=18+i*99;b=2250+10*i
       call panel_box(x,66,96,178,blue,slate,ink)
       if(j>n)then
          call center(x+48,148,'SPARE',1,steelc);cycle
       endif
       p=strip_read(j)
       label_now='RACK '//num(p%id)
       if(view==smf_view)label_now='T'//num(draft_midi%desk(j)%track)//' / CH'//num(draft_midi%desk(j)%channel)
       if(view==smf_view)then
          if(.not.any(report_midi%seat(:report_midi%lanes)==j))label_now='EXCLUDED'
       endif
       call center(x+48,72,label_now,1,merge(peach,frost,label_now=='EXCLUDED'))
       call keycap(b+6,x+4,83,20,'<',teal,'PREVIOUS INSTRUMENT',16)
       call keycap(b+7,x+72,83,20,'>',teal,'NEXT INSTRUMENT',16)
       call center(x+48,87,num(knob(p,1)+1),1,gold)
       call center(x+48,102,voice_name(knob(p,1)+1),1,milk)
       call fader(x,2350+i,knob(p,7),strip_peak(j),.false.)
       call keycap(b,x+4,168,23,'-',blue,'LOWER LEVEL',16)
       call keycap(b+1,x+69,168,23,'+',blue,'RAISE LEVEL',16)
       call center(x+48,172,num(knob(p,7)),1,mint)
       call keycap(b+2,x+4,187,23,'<',blue,'PAN LEFT',16)
       call keycap(b+3,x+69,187,23,'>',blue,'PAN RIGHT',16)
       call center(x+48,191,'P'//num(knob(p,8)-16),1,paper)
       call box(x+33,200,31,1,frost)
       call box(x+32+knob(p,8),198,3,5,orange)
       call keycap(b+4,x+4,207,42,'MUTE',merge(orange,blue,btest(p%initial,mute_bit)),hgt=17)
       call keycap(b+5,x+49,207,43,'SOLO',merge(gold,blue,btest(p%initial,solo_bit)),hgt=17)
       call keycap(b+9,x+4,226,88,'RESET',steelc,'RESTORE THIS PRESET LEVEL AND CENTRE PAN',15)
    enddo
    x=414
    p=strip_read(first_strip)
    call panel_box(x,66,80,178,brown,deep,ink)
    call soft(x+4,70,72,18,paper)
    call center(x+40,75,'MASTER',1,ink)
    call center(x+40,97,merge('CLIP','SAFE',hot>0),1,merge(orange,frost,hot>0))
    call fader(x-6,2354,master_step(p),amp,.true.)
    call keycap(2246,x+4,169,21,'-',teal,'TURN DOWN ALL RACKS',18)
    call keycap(2247,x+55,169,21,'+',teal,'TURN UP ALL RACKS',18)
    call center(x+40,174,num(master_step(p)),1,gold)
    call center(x+40,197,'LEVEL',1,ice)
    call center(x+40,213,num(nint(100*amp))//'%',1,merge(orange,mint,amp>=1.))
    call stud(x+10,233,steelc);call stud(x+70,233,steelc)
    if(view==studio_mix)then
       call footer('BACK TO SOUND / RUN THE BOARD WITH F5 AFTER RETURNING TO EDIT')
    else if(view==music_hall)then
       call footer('SAVE MIX TO KEEP THIS ROOM / EDIT A COPY TO EXPORT IT')
    else
       call footer('DRAG A FADER OR USE - AND + / P IS PAN / BACK RETURNS TO THE PRESS')
    endif
  end subroutine
  subroutine fader(x,id,value,amp,master)
    integer x,id,value,i,y,col
    real amp
    logical master
    call region(id,x+20,112,35,54)
    call box(x+35,115,5,47,ink)
    do i=0,8
       call box(x+18,115+5*i,merge(8,5,mod(i,4)==0),1,frost)
    enddo
    do i=0,11
       col=merge(mint,merge(gold,orange,i<11),i<8)
       call box(x+61,159-4*i,13,3,merge(col,ink,sqrt(amp)>=(i+1)*merge(.083,.051,master)))
    enddo
    if(amp>=1.)call box(x+60,111,15,2,orange)
    y=159-nint(42*value/31.)
    call box(x+26,y-4,24,11,ink)
    call soft(x+26,y-5,23,10,merge(gold,paper,master))
    call box(x+27,y-1,21,2,rust)
    if(key_mode.and.focus==nports)call frame(x+19,111,37,55,mint)
  end subroutine
