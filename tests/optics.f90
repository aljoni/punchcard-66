! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program optics
  use display
  use controller
  use glass,only:large_image=>expanded
  use scanlines
  implicit none
  type(monitor_bank) bank
  type(monitor_card) eye
  integer,allocatable :: reference_frame(:,:)
  integer checks,i,j,k,tone,first_val(3),pristine(0:511,0:287)
  integer,parameter :: hz(8)=[30,60,75,120,144,165,200,240]
  integer(8) now
  character(card_bytes) row
  character(:),allocatable :: saved_bytes,proof
  logical ok,monochrome
  type(layout) maze
  real a,b,c,d
  writing=.false.;root='';checks=0
  call surface(.false.,ok);call loadrm(1)
  call check(ok.and.all(screens%area%slot==1),'Classic default')
  call paint;pristine=pic
  call fx_prepare(eye,1024,576,.false.,ok)
  call check(ok.and..not.fx_active.and.fx_bytes==0,'allocation-free bypass')
  config(3)=3;call surface(.false.,ok);call paint;call magnify
  do j=0,575
     call check(all(large_image(0::2,j)==pristine(:,j/2)).and.all(large_image(1::2,j)==pristine(:,j/2)),'Classic parity')
  enddo
  config=default_screen;call surface(.false.,ok)
  hit(60)=.true.;call step_game;call paint
  call check(lab_open.and.settings_open.and.lab_area==1,'open laboratory')
  call point_mouse(260,42,1,1,1)
  call check(all(fx_trial%area%slot==2),'pointer selection linked')
  call point_mouse(80,88,1,1,1);call point_mouse(192,95,0,0,0);call point_mouse(192,95,1,-1,1)
  call check(lab_split==69.and..not.lab_drag,'drag comparison')
  hit(esc)=.true.;call step_game
  call check(all(screens%area%slot==1).and..not.settings_open,'cancel')
  call open_settings;call settings_action(1605);call settings_action(2000)
  do i=1,4
     call settings_action(2000+i)
     do j=1,i
        hit(right)=.true.;call step_game
     enddo
  enddo
  call settings_action(2032)
  call check(fx_trial%area(4)%slot==11,'custom')
  hit(enter)=.true.;call step_game
  call check(.not.screens%linked.and.all(screens%area%slot==[2,3,4,11]),'independent')
  row=pack_screens(screens)
  call check(store_text('build/panel-test.cfg',row,.true.),'atomic preference write')
  ok=unpack_screens(load_text('build/panel-test.cfg',card_bytes),bank)
  call check(ok.and.pack_screens(bank)==row,'file round trip')
  do i=1,card_bytes
     row=pack_screens(screens);row(i:i)='!'
     ok=unpack_screens(row,bank)
     call check(.not.ok.and.all(bank%area%slot==1),'invalid field')
  enddo
  ok=unpack_screens(row(:23),bank)
  call check(.not.ok,'truncated record')
  row=pack_screens(screens);row(4:4)='L'
  ok=unpack_screens(row,bank)
  call check(.not.ok,'inconsistent link')
  hit(69)=.true.;call step_game
  call check(all(screens%area%slot==1),'safe Classic')
  call start(8)
  do i=1,11
     eye%slot=i
     call fx_prepare(eye,915,515,.false.,ok)
     call check(ok,'fractional allocation')
     monochrome=any(i==[4,5,6,8,9])
     call check(fx_mono.eqv.monochrome,'material controls cues')
     call check((index(screen_hint(direction_card(7)),'BEAM')>0).eqv.monochrome,'Clock Skew cue')
     call check((index(screen_hint('START FROM A GOLD OUTPUT'),'SOLID')>0).eqv.monochrome,'wire cue')
     call draw_chip(standard_chip(g_not,0,0),32,32,16,0,.true.)
     if(monochrome)then
        call check(pic(25,32)==ink.and.pic(24,32)==milk.and.pic(39,32)==milk,'hollow input and solid output')
     else
        call check(pic(25,32)==sky.and.pic(39,32)==gold,'original pin colours')
     endif
     call paint;pristine=pic
     call fx_process(1000_8)
     call check(all(pic==pristine),'artwork immutable')
     if(i==1)cycle
     call check(minval(fx_pixels)>=0.and.maxval(fx_pixels)<=16777215.and.maxval(fx_pixels)>500000,'bounded output')
     reference_frame=fx_pixels
     serial_rows=.true.
     call fx_release
     call fx_prepare(eye,915,515,.false.,ok)
     call paint;call fx_process(1000_8)
     call check(all(fx_pixels==reference_frame),'serial and threaded output identical')
     serial_rows=.false.
     a=47.5;b=255.5;c=2*a/sw-1;d=2*b/sh-1
     call fx_pointer(a,b)
     call check(abs(a-(1+c*(1+fx_bend*(c*c+d*d)))*sw*.5)<.0001,'pointer X')
     call check(abs(b-(1+d*(1+fx_bend*(c*c+d*d)))*sh*.5)<.0001,'pointer Y')
     if(i==3)then
        pic=0
        call fx_spill(-2,114,red,54)
        call cut_video;call fx_process(2000_8)
        call check(maxval(fx_pixels(8:16,196:208))>int(z'100000'),'off-screen lamp')
     endif
  enddo
  do i=1,9
     eye%own=dial_min;eye%own(1)=i
     call fx_prepare(eye,512,288,.false.,ok);call paint;call fx_process(9000000_8)
     call check(ok.and.fx_history==0,'response disabled')
     eye%own=dial_max;eye%own(1)=i
     call fx_prepare(eye,1067,600,.false.,ok);call paint;call fx_process(18000000_8)
     call check(ok.and.fx_history==12*512*288.and..not.fx_reseed,'extreme settings')
  enddo
  call fx_prepare(eye,3840,2160,.false.,ok,2000_8)
  call check(.not.ok.and..not.fx_active.and.fx_bytes==0.and..not.allocated(fx_pixels),'refuse under budget')
  call fx_prepare(eye,huge(1),1,.false.,ok)
  call check(.not.ok,'oversized surface')
  do i=1,3
     eye%own=cards(:,1)
     eye%own(18+i)=6
     do j=1,size(hz)
        call fx_prepare(eye,512,288,.false.,ok)
        call cut_video
        pic=merge(0,16777215,i==3)
        call fx_process(0_8)
        call check(all(fx_pixels==pic),'first exposure')
        pic=16777215-pic
        ! Exactly 200 ms even when it ends between refresh boundaries.
        do k=1,(hz(j)+4)/5
           now=min(200000000_8,1000000000_8*k/hz(j))
           call fx_process(now)
        enddo
        tone=iand(fx_pixels(0,0),255)
        if(j==1)first_val(i)=tone
        call check(abs(tone-first_val(i))<=1.and.tone>0.and.tone<255,'refresh response')
        call fx_process(now)
        call check(iand(fx_pixels(0,0),255)==tone,'zero display time')
        call cut_video;call fx_process(now)
        call check(all(fx_pixels==pic),'scene cut')
     enddo
  enddo
  eye%slot=6;call fx_prepare(eye,960,540,.false.,ok)
  call check(ok.and.fx_reseed,'resize')
  call paint;call fx_process(1_8)
  eye%slot=3;call fx_prepare(eye,960,540,.false.,ok)
  call check(fx_reseed,'technology')
  call paint;call fx_process(2_8)
  call back(0);pic=ink;call fx_process(3_8);tone=fx_pixels(480,270)
  call fx_process(2000000000_8)
  call check(fx_pixels(480,270)==tone,'no old phosphor on rewind')
  call action(1801);saved_bytes=packed(job,'BAY')
  call example(maze,1)
  do i=1,11
     eye%slot=i;call fx_prepare(eye,512,288,.false.,ok)
     call paint;call fx_process(1000000_8*i)
     call check(saved_bytes==packed(job,'BAY'),'export independent')
     call begin_search(maze,all_tubes,2,0)
     do while(search_status==busy)
        call search_slice(128)
     enddo
     call check(search_status==solved,'automatic route')
     if(i==1)proof=candidate
     call check(proof==candidate.and.len(proof)==len(candidate),'deterministic solver')
  enddo
  call fx_release
  print '(a,i0)','PASS display checks ',checks
contains
  subroutine check(success,msg)
    logical success
    character(*)msg
    if(.not.success)then
       print *,checks,msg
       error stop 'display regression'
    endif
    checks=checks+1
  end subroutine
end program
