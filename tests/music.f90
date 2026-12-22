! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Two fresh processes, no human profile. The second has only pressed paper.
program recital
  use operator_station
  use, intrinsic :: ieee_arithmetic
  implicit none
  type(layout) lay,altered
  type(volume) boxset,restored
  type(transcription) song
  type(estimate) bill
  type(choices_music) spec
  type(console_bus) bus
  type(chip) unit_chip
  integer checks,i,j,k,u,m,n,reg(4)
  integer(8),allocatable :: capture_bits(:)
  real block(2,block_n),block2(2,block_n)
  integer(2) pcm(2,block_n)
  character(96) msg
  character(512) opt
  character(:),allocatable :: raw,input,track
  logical ok
  checks=0
  call get_command_argument(1,opt)
  if(trim(opt)=='--press')then
     if(exists('phrase.mid').or.exists('press.p66bay'))error stop 'use empty directory'
     track=hex('00ff03045245454400ff58040402180800ff510307a12000c00400903c70204050203c0000400000ff2f00')
     input=hex('4d54686400000006000000010060')//chunk(track)
     call expect(store_text('phrase.mid',input,.false.),'test source')
     call parse_smf(load_text('phrase.mid',midi_bytes),song,msg)
     call expect(msg==''.and.song%n==2.and.song%names(1)=='REED','format zero running status')
     call compile_smf(song,spec,bill,lay)
     call expect(bill%issue==''.and.bill%lanes==2.and.bill%peak==2,'polyphony')
     call press(lay,'press.p66bay')
     call remove_file('phrase.mid')
     print *,'Pressed MIDI to paper and removed the original'
     stop
  endif
  if(exists('synthetic'))error stop 'use a fresh directory'
  call at_root(files,'synthetic');writing=.true.
  if(.not.make_dir(files%data))error stop
  call studio_start;call loadrm(1);call show_screen(title)
  call expect(.not.exists('phrase.mid'),'no source MIDI')
  raw=load_text('press.p66bay',max_file)
  call unpack(raw,restored,.false.,msg)
  call expect(msg=='','fresh process playback '//msg)
  lay=restored%bays(1)%plan
  call expect(lay%wiring%n==7.and.lay%wiring%m==28,'two reader banks')
  call machine_proof(lay,5)
  call parse_cases
  call sounds
  do i=1,room_count
     call factory_room(lay,i)
     call expect(safe_layout(lay).and.fits_stage(lay),'safe template '//num(i))
     boxset%bays(1)%plan=lay
     raw=packed(boxset,'BAY')
     call unpack(raw,restored,.false.,msg)
     call expect(msg=='','factory import '//num(i)//' '//msg)
     call expect(raw==packed(restored,'BAY'),'canonical bytes')
     ! Gameplay equivalence intentionally rejects Workbench plans.
     altered=lay;altered%wiring%bench=.false.
     restored%bays(1)%plan%wiring%bench=.false.
     call expect(same_patch(altered%wiring,restored%bays(1)%plan%wiring),'patch parity')
     call mount(lay%wiring);call power_on;call allocate_tape
     call expect(.not.memory_error,'allocation')
     if(i<=2)then
        if(i==1)call machine_proof(lay,15)
        call mount(lay%wiring);call power_on;call allocate_tape
        call empty_bus(bus)
        n=merge(3600,14400,i==1)
        if(i==2)then
           call press(lay,'canon.p66bay')
           open(newunit=u,file='canon.events',access='stream',form='unformatted',status='replace')
           open(newunit=m,file='canon.pcm',access='stream',form='unformatted',status='replace')
        endif
        do j=1,n
           call orchestra(bus,block,.true.)
           if(i==2)then
              write(u)bits(:rack%n),bus%starts,bus%active
              if(mod(j,60)==1)write(m)block
           endif
           call clock_board(0)
           if(mod(j,80*lay%wiring%c(1)%arg)==0)then
              do k=2,rack%n,3
                 call expect(position_of(bits(k))==1,'synchronised seam')
                 call expect(freight%bin(3*k-1)%n==1,'head never empty')
              enddo
           endif
        enddo
        if(i==2)then
           close(u);close(m)
           call expect(bus%starts==1956,'all four parts')
        else
           call expect(bus%starts==104,'title arrangement')
        endif
        call expect(holes(freight%bin(5),1,1)==holes(lay%wiring%stock(2)%parcel,1,1),'loop')
     else if(i==4.or.i==5)then
        capture_bits=bits
        do j=1,512
           call clock_board(0)
        enddo
        call expect(position_of(bits(2))==1.and.bits(3)==capture_bits(3),'loop tape')
     endif
  enddo
  call controls_test
  print '(a,i0)','PASS Music Hall checks ',checks
contains
  subroutine expect(condition,name)
    logical condition
    character(*) name
    if(.not.condition)then
       print *,'FAIL ',trim(name)
       error stop 2
    endif
    checks=checks+1
  end subroutine
  subroutine press(b,path)
    type(layout) b
    character(*) path
    type(volume) v
    v%bays(1)%plan=b
    call expect(store_text(path,packed(v,'BAY'),.false.),'save machine')
  end subroutine
  function hex(s) result(bytes)
    character(*) s
    character(len(s)/2) bytes
    integer h,x
    do h=1,len(bytes)
       read(s(2*h-1:2*h),'(z2)')x
       bytes(h:h)=achar(x)
    enddo
  end function
  function chunk(t) result(bytes)
    character(*) t
    character(:),allocatable :: bytes
    integer p
    bytes='MTrk'
    do p=24,0,-8
       bytes=bytes//achar(ibits(len(t),p,8))
    enddo
    bytes=bytes//t
  end function
  subroutine machine_proof(b,period)
    type(layout) b
    type(patch) rewired
    integer period,h,x,y,gate,wire_id
    integer(8) before(3)
    logical worked
    call mount(b%wiring);call power_on
    gate=3
    call expect(btest(bits(gate),7).and.bits(4)==1,'reader and lamp')
    call empty_bus(bus);call orchestra(bus,block,.true.,gate)
    call expect(bus%active==1.and.maxval(abs(block))>.001,'solo')
    rewired=b%wiring
    wire_id=findloc(rewired%l(:rewired%m)%ip,8,dim=1)
    call expect(wire_id>0,'gate lead exists')
    rewired%l(wire_id)=rewired%l(rewired%m);rewired%m=rewired%m-1
    call mount(rewired);call power_on;call empty_bus(bus);call orchestra(bus,block2,.true.,gate)
    call expect(bus%active==0.and.bits(4)==1.and.all(block2==0),'disconnected voice but lamp still on')
    call mount(b%wiring);call power_on;call allocate_tape;call pack_frame(1)
    worked=perforate(5,1,1,128,.true.)
    call reader_signals(2);call energise(.false.)
    call expect(worked.and..not.btest(bits(3),7).and.bits(4)==0,'ordinary keypunch clears gate and lamp')
    call unpack_frame(1)
    call empty_bus(bus);call orchestra(bus,block2,.true.,gate)
    call expect(all(block2==block).and.bits(4)==1,'restore music exactly')
    do h=1,period-1
       call clock_board(0)
    enddo
    call expect(position_of(bits(2))==1,'hold duration')
    call clock_board(0)
    call expect(position_of(bits(2))==2,'step')
    rewired=b%wiring;rewired%c(1)%arg=2
    call mount(rewired);call power_on
    call clock_board(0);call clock_board(0)
    call expect(position_of(bits(2))==2,'faster motor')
    if(period==15)then
       do h=3,159
          call clock_board(0)
       enddo
       call allocate_tape;call pack_frame(1);before=bits(1:3)
       x=holes(freight%bin(5),1,1);y=holes(freight%bin(4),1,1)
       call clock_board(0)
       call expect(position_of(bits(2))==1.and.holes(freight%bin(5),1,1)==y,'automatic dual transfer')
       call unpack_frame(1)
       call expect(all(bits(1:3)==before).and.holes(freight%bin(5),1,1)==x.and.&
           holes(freight%bin(4),1,1)==y,'rewind both transfers')
    endif
  end subroutine
  subroutine parse_cases
    integer h,z,n1,slot
    character(:),allocatable :: prologue,payload,t
    prologue=hex('4d54686400000006000100020060')//chunk(hex('00ff510307a12060ff51030f424060ff2f00'))
    track=hex('00c02800b0407f00903c60103c7f109923600089230010803c00003c0030b0400000e0010260ff2f00')
    input=prologue//chunk(track)
    do h=0,len(input)-1
       call parse_smf(input(:h),song,msg)
       call expect(msg/='','truncation')
    enddo
    call parse_smf(input,song,msg)
    call expect(msg==''.and.song%n==3.and.song%tempos==2.and.song%seats==2,'format one')
    call expect(song%duration==1500.and.song%notes(1)%stop==500.and.song%notes(2)%stop==500,'sustain overlap')
    call expect(song%bends==1.and.song%notes(3)%model==14,'bend warning and percussion')
    call set_patch(song%desk(1)%sound,2,60,2);call set_knob(song%desk(1)%sound,5,12)
    spec%strip=.true.;spec%transpose=-48
    call compile_smf(song,spec,bill,lay)
    call expect(bill%issue==''.and.bill%lanes==3.and.bill%clamped==1,'tape')
    call expect(knob(lay%wiring%c(3),1)==1.and.knob(lay%wiring%c(6),5)==12.and.&
         knob(lay%wiring%c(9),1)==13,'per-part override')
    spec%part=1;call compile_smf(song,spec,bill)
    call expect(bill%issue/='','empty track')
    spec=choices_music();spec%channel=10;call compile_smf(song,spec,bill)
    call expect(bill%n==1,'channel')
    spec=choices_music()
    call parse_smf(prologue//chunk(hex('00ff2f00')),song,msg);call expect(msg/='','empty file')
    call parse_smf(prologue//chunk(hex('ffffffff0000903c4000ff2f00')),song,msg);call expect(msg/='','VLQ')
    call parse_smf(prologue//chunk(hex('0090ff0300ff2f00')),song,msg);call expect(msg/='','status')
    call parse_smf(prologue//chunk(hex('00ff510300000000ff2f00')),song,msg);call expect(msg/='','zero tempo')
    call parse_smf(prologue//chunk(hex('00903c40ffffff7f803c4000ff2f00')),song,msg);call expect(msg/='','duration')
    call parse_smf(repeat('0',midi_bytes+1),song,msg);call expect(msg/='','size')
    payload=repeat(hex('00903c63'),32769)//hex('00ff2f00')
    call parse_smf(prologue//chunk(payload),song,msg);call expect(msg/='','note budget')
    payload=repeat(hex('00903c63'),257)//hex('00ff2f00')
    call parse_smf(prologue//chunk(payload),song,msg);call expect(msg=='','parse dense')
    call compile_smf(song,spec,bill);call expect(bill%issue/='','reader budget')
    payload=hex('00c001009040606080400000c028009040646080400000ff2f00')
    call parse_smf(prologue//chunk(payload),song,msg)
    call expect(msg==''.and.song%seats==2,'programme change')
    call expect(store_text('review.mid',prologue//chunk(payload),.false.),'test mapping')
  end subroutine
  subroutine sounds
    use voices
    integer h,x,l,tag,key
    real vel
    type(console_bus) twin
    unit_chip%id=1
    call expect(abs(midihz(69)-440.)<.001.and.abs(midihz(81)-880.)<.001,'tuning')
    do h=1,instrument_count
       call set_patch(unit_chip,h,60,0)
       call empty_bus(bus);call empty_bus(twin)
       call play_contacts(bus,unit_chip,17);call play_contacts(twin,unit_chip,17)
       call render_bus(bus,block);call render_bus(twin,block2)
       call expect(all(ieee_is_finite(block)).and.all(block==block2).and.maxval(abs(block))>0.,'preset repeat')
       call expect(bus%starts==2.and.bus%active==2,'chord')
       call expect(bus%v(1)%rise==40+35*knob(unit_chip,13)**2,'envelope')
    enddo
    call set_patch(unit_chip,8,69,0);call set_knob(unit_chip,8,0)
    call empty_bus(bus);call play_contacts(bus,unit_chip,1);call render_bus(bus,block)
    call expect(maxval(abs(block(2,:)))==0.and.maxval(abs(block(1,:)))>.001,'pan')
    call expect(abs(bus%v(1)%inc*48000.-440.)<.001,'pitch increment')
    call release_bus(bus)
    do l=1,280
       call render_bus(bus,block)
    enddo
    call expect(all(block==0.).and.all(bus%v%slot==0),'release to rest')
    call set_patch(unit_chip,5,60,2);call empty_bus(bus)
    call gate_info(unit_chip,code_for(72,16,1),1,key,vel,tag)
    call expect(key==72.and.tag==1.and.vel==.25,'binary pitch / accent')
    do h=1,3
       bus%active=0;bus%v%met=.false.
       call play_contacts(bus,unit_chip,code_for(72,16,h/3));call render_bus(bus,block)
       call expect(bus%starts==1+h/3,'legato and retrigger')
    enddo
    call empty_bus(bus);call set_patch(unit_chip,6,52,0)
    do h=1,12
       unit_chip%id=h;call play_contacts(bus,unit_chip,4095)
    enddo
    call render_bus(bus,block)
    call expect(bus%active==128.and.bus%over==16.and.all(ieee_is_finite(block)),'bounded voices')
  end subroutine
  subroutine controls_test
    integer h,original
    mute=0;assignments=house
    call show_screen(title)
    call mount(lay%wiring);call power_on;capture_bits=bits;reg=[words_used,rack_epoch,rack%n,rack%m]
    call music_tick(pcm,0);call expect(hall_time==1.and.stage_number==1,'title power')
    call action(2000);call paint_station
    call expect(view==music_hall.and.hall_time==1,'visit live title')
    call action(2014);call music_tick(pcm,0);call expect(hall_time==1,'pause')
    call action(2014);call action(2007);call action(2008)
    levels=[70,55,80];call keep_music;levels=0;assignments=house;call load_music_settings
    call expect(assignments(1)==2.and.all(levels==[70,55,80]),'persistent mix')
    do h=1,100
       call music_tick(pcm,0)
       call expect(maxval(abs(int(pcm)))<=30380,'limiter')
    enddo
    call expect(all(capture_bits==bits).and.all(reg==[words_used,rack_epoch,rack%n,rack%m]),'isolated registers')
    call action(2016);call action(2018);call music_tick(pcm,0)
    call expect(score_bus%active==1,'cello alone')
    call action(2019);call music_tick(pcm,0)
    call expect(score_bus%active==0,'mute cello')
    call action(2010);call confirm(.false.);call expect(assignments(1)==2,'cancel')
    call action(2011);call confirm(.true.);call expect(all(assignments==house),'restore')
    call assign_stage(lay);call expect(assignments(1)==0,'personal room')
    call start_score(1,0);call expect(score%info%name==lay%info%name,'personal read')
    call confirm_music(2010);call expect(exists(music_path(1)),'personal survives')
    call expect(store_text(music_path(1),'bad',.true.),'damage fixture')
    call start_score(1,0);call expect(score%info%name==programmes(1),'safe fallback')
    call expect(store_text(join(root,'music.cfg'),'bad',.true.),'damage prefs')
    call load_music_settings;call expect(all(assignments==house),'safe configuration')
    call music_back;call expect(view==title,'leave')
    import_source=title;call midi_file('review.mid')
    call expect(view==smf_view,'import panel')
    call paint_station;call action(2117);call paint_station
    call action(2041);call music_back;call action(2105)
    call expect(knob(draft_midi%desk(1)%sound,1)==1.and.music_section==2,'part one')
    call music_back;call expect(view==title.and..not.allocated(draft_midi%notes),'cancel import')
    call midi_file('review.mid');call action(2116)
    call expect(view==workbench.and..not.allocated(draft_midi%notes),'paper only')
    call paint_station;chosen=.false.;chosen(3)=.true.;call action(2028)
    original=knob(board%wiring%c(3),1);call action(2041);call music_back
    call expect(knob(board%wiring%c(3),1)/=original,'edit instrument')
    call undo(-1);call expect(knob(board%wiring%c(3),1)==original,'undo')
    call undo(1);call expect(knob(board%wiring%c(3),1)/=original,'redo')
    call action(2000);call expect(view==music_hall.and.venue==5,'bench context')
    call action(2009);call expect(view==workbench.and.clip%n==16,'copy to clipboard')
  end subroutine
end program
