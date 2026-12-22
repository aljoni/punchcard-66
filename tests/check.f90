! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
program check_game
  use controller
  use display
  implicit none
  integer i,j,k,u,v,q,a,b,x,y,n,stepcount,checks,high,low,snap(nreg),id,prior,saved_head
  integer(kind=2) pcm(800)
  logical solid
  integer belt
  checks=0
  writing=.false.
  call loadrm(1)
  call verify(size(regs)==30.and.px==sx.and.py==sy,'spawn and register file')
  call verify(solid(hw-1,py,hw,hh,0),'left boundary')
  call verify(solid(8193-hw,py,hw,hh,0),'right boundary')
  call verify(solid(px,py+1,hw,hh,0),'floor')
  call verify(.not.solid(px,py,hw,hh,0),'feet exactly on floor')
  call verify(solid(px,hh+463,hw,hh,0),'HUD ceiling')
  px=ex; py=ey
  call cycle(0,0,0)
  call verify(won==0,'door locked without card')
  call reset
  high=py
  do i=1,50
     call cycle(0,1,0)
     high=min(high,py)
  enddo
  call verify(py==sy.and.ground==1.and.high==sy-840,'high jump and no auto bounce')
  call reset
  low=py
  do i=1,55
     call cycle(0,merge(1,0,i==1),0)
     low=min(low,py)
  enddo
  call verify(low>high.and.low<sy.and.py==sy,'short jump')
  call reset
  call row(1,3,12,1)
  do i=1,15
     call cycle(0,1,0)
     call verify(py>=13*tile+hh,'head collision')
  enddo
  call loadrm(1)
  px=7*tile+hw
  call cycle(1,0,0)
  call cycle(1,1,0)
  call verify(vy<0.and.ground==0,'coyote time')
  call reset
  ground=0; py=sy-30; vy=25
  do i=1,3
     call cycle(0,1,0)
  enddo
  call verify(vy<0,'jump buffer')
  call loadrm(3)
  call cycle(0,0,1)
  call verify(phase==0,'swap locked')
  px=10*tile; py=13*tile; phase=1
  call cycle(0,0,0)
  call verify(ground==1,'A support')
  call cycle(0,0,1)
  call verify(ground==0.and.phase==2,'B releases A support')
  call loadrm(4)
  do i=1,295
     call cycle(1,0,0)
  enddo
  call verify(plug(1)==1.and.bx(1)==padx(1).and.px<=bx(1)-hw-bw,'push, latch, block')
  call verify(.not.ready(),'pad alone insufficient')
  call loadrm(6)
  call shuttle(1,0,x,y)
  px=x+340; py=y; ground=2
  do i=1,400
     call cycle(0,0,0)
     call shuttle(1,ticks,x,y)
     call verify(ground==2.and.px==x+340.and.py==y,'shuttle follows both ways')
  enddo
  call loadrm(7)
  call verify(belt(8*tile,14*tile)==20.and.belt(27*tile,5*tile)==-20,'both tape directions')
  call loadrm(8)
  px=fx(1); py=ey; phase=1
  lit(1)=1
  call cycle(0,0,0)
  call verify(dead==1.and.danger(),'live beam')
  dead=0; lit(2)=1
  call cycle(0,0,0)
  call verify(dead==0.and.ready().and..not.danger(),'both relays required')
  call start(1)
  held(right)=.true.
  do i=1,110
     call step_game
     if(dead/=0) exit
  enddo
  call verify(dead==1,'current under gap')
  held=.false.
  do i=1,30
     call step_game
  enddo
  call verify(dead==0.and.ground==1.and.death_count==1,'automatic recovery')
  call hold_restart
  call verify(px==sx.and.ticks==0.and.available==0,'restart')
  do i=1,1270
     call step_game
  enddo
  call verify(available==900,'bounded history')
  call back(900)
  call verify(ticks==370.and.available==0,'rewind after ring wrap')
  call focus_pause
  call step_game
  call verify(view==paused.and.ticks==370,'focus pause')
  hit(esc)=.true.; call step_game
  call verify(view==running,'unpause')
  ! Both streams are tested. First, H playback must restore an arbitrary
  ! live snapshot and must never commit progress. Then use the exact same
  ! key states to complete every bay through the regular input handler.
  stepcount=0
  do id=1,nroom
     call start(id)
     do j=1,16
        call step_game
     enddo
     snap=regs; saved_head=head; prior=elapsed
     hit(kh)=.true.; call step_game
     do while(replay_end==0)
        call step_game
        call verify(replay/=0.and.dead==0,'demo alive')
        if(mod(ticks,19)==0) call paint
     enddo
     call verify(won==1.and.tube==1.and.bests(id)==0,'watching earns nothing')
     do j=1,80
        call step_game
     enddo
     call verify(all(regs==snap).and.head==saved_head.and.elapsed==prior,'restore snapshot')
     call hold_restart
     n=0
     do j=offset(id),offset(id+1)-1
        q=mod(records(j),16)
        do i=1,records(j)/16
           held(left)=mod(q,4)==0; held(right)=mod(q,4)==2
           held(space)=btest(q,2); hit(ke)=btest(q,3)
           call step_game
           n=n+1
           call verify(dead==0.and..not.solid(px,py,hw,hh,0),'valid robot position')
           do k=1,nb
              call verify(.not.solid(bx(k),by(k),bw,bh,k),'valid core position')
           enddo
           if(mod(n,17)==0) call paint
        enddo
     enddo
     held=.false.
     call verify(view==cleared.and.tube==1.and.won==1.and.ready(),'complete with tube')
     call verify(bests(id)==n.and.bottles(id)==1.and.ticks==n,'exact clock and score')
     stepcount=stepcount+n
     call paint
     do j=1,16
        call step_game
     enddo
     hit(enter)=.true.; call step_game
     if(id<nroom) call verify(view==running.and.room==id+1,'next room')
  enddo
  call verify(finished.and.view==ending.and.sum(bottles)==12,'ending')
  call paint
  writing=.true.; call at_root(files,'build/controller-profile')
  mute=1; call persist; call persist(.true.)
  bests=0; bottles=0; unlocked=1; mute=0
  call read_profile(files,bests,bottles,mute)
  unlocked=min(nroom,count(bests>0)+1)
  finished=all(bests>0)
  call verify(finished.and.sum(bests)==stepcount.and.mute==1.and.unlocked==12,'save round trip')
  writing=.false.
  do i=title,ending
     view=i
     call paint
     call verify(count(pic/=ink)>20000,'draw screen')
  enddo
  ! Test every bar, all event voices and the mute ramp.
  a=0
  do j=1,2360
     call synth(pcm,800,merge(j/90,0,mod(j,90)==0.and.j<=1080),0,0)
     a=max(a,maxval(abs(int(pcm))))
  enddo
  call verify(a>2500.and.a<30000,'audio range')
  call synth(pcm,800,1,1,0)
  call verify(all(pcm(600:)==0),'mute')
  print '(a,i0,a,i0,a,i0)','PASS  checks ',checks,'  controller ticks ',stepcount,'  PCM peak ',a
contains
  subroutine hold_restart
    call key_event(kr,.true.,.false.,1000000000_8)
    call step_game(1000000000_8)
    call step_game(1750000000_8)
    call key_event(kr,.false.,.false.,1760000000_8)
  end subroutine
  subroutine verify(ok,what)
    logical ok
    character(*) what
    checks=checks+1
    if(ok) return
    print *,what,' room ',room,' tick ',ticks,' x ',px,' y ',py
    error stop 'check failed'
  end subroutine
end program
