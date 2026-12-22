C SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
C     Dedicated game effects. The score comes from a second rack.
      subroutine synth(buf,n,event,quiet,soften)
      implicit none
      integer n,event,quiet,soften
      integer*2 buf(n)
      integer i,j,age,fx,seed
      real beat,a,env,pi,omega(0:96),loud,grain,g,f,h
      real phase1,btime,amp,ring,pan
      logical readyfx
      save readyfx,fx,age,omega,seed,phase1,loud
      data readyfx/.false./,fx/0/,age/0/,seed/387/
      data phase1/0./,loud/0./
      pi=3.14159265
      beat=2.*pi/48000.
      if(readyfx) go to 20
      readyfx=.true.
      do 10 i=0,96
   10 omega(i)=beat*440.*2.**((i-69)/12.)
   20 if(event.ne.0) then
         fx=event
         age=0
         phase1=0.
      endif
      amp=.36
      if(soften.ne.0) amp=.18
      if(quiet.ne.0) amp=0.
      do 100 i=1,n
      seed=mod(seed*25173+13849,65536)
      grain=seed/32768.-1.
      a=0.
C     Play a separate effects voice. Frequency sweeps integrate
C     phase, so picking a new instantaneous pitch never clicks.
      g=0.
      if(fx.le.0.or.age.gt.48000) go to 90
      btime=age/48000.
      f=440.
      h=.25
      ring=0.
      pan=.12
C     A single escapement voice even with a bank of 1000 punches.
      if(fx.ge.13) then
         pan=.046+.009*mod(fx,5)
         f=120.+41.*mod(fx,7)+1300.*exp(-190.*btime)
         ring=.09+.16*exp(-130.*btime)
         h=.13
         if(fx.eq.13.or.fx.eq.14) then
            ring=.28*exp(-90.*mod(btime,.023))
            f=180.+240.*exp(-120.*btime)
         else if(fx.eq.17.or.fx.eq.18) then
            pan=.118
            f=650.+180.*sin(140.*btime)
            ring=.045
         else if(fx.eq.20) then
            pan=.16
            f=91.
            ring=.04
         endif
         go to 85
      endif
      go to (71,72,73,74,75,76,77,78,79,80,81,82),fx
   71 f=270.+3400.*btime
      pan=.17
      go to 85
   72 f=91.
      ring=.32
      pan=.07
      go to 85
   73 f=940.-4500.*btime
      ring=.09
      pan=.10
      go to 85
   74 f=omega(69+mod(age/3200,4)*4)/beat
      pan=.31
      go to 85
   75 f=155.+330.*min(1,age/2900)
      ring=.12
      pan=.22
      go to 85
   76 f=omega(81+min(2,age/3400)*5)/beat
      pan=.46
      go to 85
   77 f=420.*exp(-6.*btime)
      ring=.42
      pan=.42
      go to 85
   78 f=omega(60+min(4,age/4600)*5)/beat
      pan=.87
      go to 85
   79 f=555.
      h=.15
      pan=.06
      go to 85
   80 f=omega(62+min(2,age/2700)*7)/beat
      pan=.24
      go to 85
   81 f=1050.-2500.*btime
      pan=.32
      ring=.18
      go to 85
   82 f=omega(57+min(7,age/4700)*3)/beat
      pan=.98
   85 if(btime.ge.pan) fx=0
      phase1=mod(phase1+f*beat,2.*pi)
      env=min(1.,age/120.)*max(0.,1.-btime/pan)
      g=env*(h*(sin(phase1)+.18*sin(3.*phase1))+ring*grain)
   90 loud=loud+min(.001,max(-.001,amp-loud))
      buf(i)=int(30000.*max(-1.,min(1.,loud*(a+1.63*g))),2)
      age=min(age+1,50000)
  100 continue
      return
      end
