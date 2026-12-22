C SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
C     "Night shift" - a 16-bar score for electric piano, bass,
C     struck glass, relay percussion and the tape motor. All waves
C     are made at 48 kHz. A step is 150 ms (100 BPM sixteenths).
      subroutine synth(buf,n,event,quiet,soften)
      implicit none
      integer n,event,quiet,soften
      integer*2 buf(n)
      integer chord(4,8),root(8),tune(32),lead(16),bass(16)
      integer i,j,k,m,s,b,p,q,u,note,age,fx,pos,seed
      real beat,t,a,z,pi,omega(0:96),loud,grain,env,g,f,h
      real phase1,btime,amp,ring,pan
      save pos,fx,age,omega,seed,phase1,loud
      data pos/-1/,fx/0/,age/0/,seed/387/,phase1/0./,loud/0./
      data root/38,43,36,41,35,40,33,37/
      data chord/53,57,60,64,53,57,59,62,52,55,59,62,52,55,57,60,
     1 50,54,57,61,50,54,56,59,48,52,55,59,53,56,59,62/
      data bass/0,-1,-1,-1,-1,-1,7,-1,12,-1,-1,7,-1,-1,0,-1/
      data tune/2,0,3,0,0,0,1,0,4,0,2,0,0,3,0,0,
     1 0,0,4,0,0,3,0,1,0,0,2,0,1,0,0,0/
      data lead/0,0,0,1,0,0,2,0,0,0,3,0,0,0,0,4/
      pi=3.14159265
      beat=2.*pi/48000.
      if(pos.ge.0) go to 20
      pos=0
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
      p=mod(pos,7200)
      s=pos/7200
      b=s/16
      k=mod(b,8)+1
      j=mod(s,16)+1
      seed=mod(seed*25173+13849,65536)
      grain=seed/32768.-1.
      a=0.
C     Monophonic bass, plucked with a short attack.
      q=j
   30 if(bass(q).ge.0) go to 40
      q=q-1
      go to 30
   40 u=(j-q)*7200+p
      t=u/48000.
      z=omega(root(k)+bass(q))*u
      env=min(1.,u/310.)*exp(-5.5*t)
      if(j.eq.16.or.bass(min(j+1,16)).ge.0)
     1 env=env*min(1.,(7200-p)/460.)
      a=a+env*(.30*sin(z)+.053*sin(2.*z))
C     Two sustained syncopated chord stabs per bar.
      u=mod(pos,115200)
      if(u.ge.64800) u=u-64800
      t=u/48000.
      env=min(1.,u/750.)*exp(-6.*t)
      env=env*min(1.,(50400-u)/900.)
      if(env.le.0.) go to 60
      do 50 m=1,4
      z=omega(chord(m,k))*u
   50 a=a+env*(.066*sin(z)+.014*sin(2.002*z))
   60 note=tune(mod(s,32)+1)
      if(b.ge.8.and.mod(j,2).eq.0) note=lead(j)
      if(note.eq.0.or.b.eq.7.or.b.eq.15) go to 70
      z=omega(chord(note,k)+12)*p
      env=min(1.,p/160.)*exp(-p/3000.)*min(1.,(7200-p)/360.)
      a=a+env*(.148*sin(z)+.045*sin(2.01*z))
   70 t=p/48000.
      if(mod(j,8).eq.1.or.j.eq.12)
     1 a=a+.21*exp(-35.*t)*sin(350.*t+4.*(1.-exp(-90.*t)))
      if(mod(j,8).eq.5) a=a+.11*grain*exp(-53.*t)
      if(mod(j,4).eq.3) a=a+.055*grain*exp(-96.*t)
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
      pos=mod(pos+1,1843200)
      age=min(age+1,50000)
  100 continue
      return
      end
