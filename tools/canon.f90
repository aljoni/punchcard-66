! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Offline, reproducible press run. Output is CC BY 4.0 (music/canon).
program cut_canon
  use midi_press
  use music_press, only: layout,holes,num
  use pc_files
  ! Write LF on every host, including Windows.
  implicit none
  type(transcription) song
  type(estimate) bill
  type(choices_music) opt
  type(layout) plan
  character,parameter :: eol=achar(10)
  character(80) msg
  character(:),allocatable :: actual,expected
  character(:),allocatable :: line,chunk
  integer part,n,i,j,unit,marks(3600),starts(4),word,last
  call parse_smf(load_text('music/canon/canon_per_3_violini_e_basso.mid',midi_bytes),song,msg)
  if(msg/='')error stop msg
  starts=[593,577,561,225]
  if(song%n/=1956.or.song%tempo/=55.or.any(song%used(1:4)/=starts))error stop 'wrong edition'
  ! One quarter occupies 16 columns with a four-tick motor (56.25 bpm).
  ! Snap both ends independently. No pitch, articulation or gate is inserted.
  do i=1,song%n
     associate(s=>song%notes(i))
       s%at=grid(s%at);s%stop=grid(s%stop)
     end associate
  enddo
  song%duration=grid(song%duration)
  opt%period=4
  open(newunit=unit,file='build/canon.inc',status='replace',access='stream',form='unformatted')
  write(unit)'! SPDX-License-Identifier: CC-BY-4.0',eol,&
       '! Pachelbel / Mutopia 2047 / Michael Fischer v. Mollard. Adapted by tools/canon.f90.',eol,&
       '! Four piles of 45 ordinary cards. One decimal word per 12-hole column.',eol,&
       '    integer,save :: canon(3600,4)',eol
  do part=1,4
     opt%channel=part
     call compile_smf(song,opt,bill,plan)
     if(bill%issue/='')error stop bill%issue
     if(bill%width/=3600.or.bill%lanes/=1.or.bill%n/=starts(part))error stop 'incomplete press run'
     do i=1,3600
        j=(i-1)/80
        marks(i)=holes(plan%wiring%stock(merge(2,1,j==0))%parcel,max(1,j),1+mod(i-1,80))
     enddo
     n=0;last=0
     do i=1,3600
        word=marks(i)
        if(word/=last.and.word/=0)n=n+1
        last=word
     enddo
     if(n/=starts(part))error stop 'lost a note'
     line='    data canon(:,'//num(part)//') / &'
     i=1
     do while(i<=3600)
        j=i+1
        do while(j<=3600)
           if(marks(j)/=marks(i))exit
           j=j+1
        enddo
        chunk=num(marks(i))
        if(j>i+1)chunk=num(j-i)//'*'//chunk
        if(len(line)>104.or.i==1)then
           if(i/=1)line=line//' &'
           write(unit)line,eol
           line='      '
        endif
        line=line//chunk//merge(',','/',j<=3600)
        i=j
     enddo
     write(unit)line,eol
  enddo
  close(unit)
  actual=load_text('build/canon.inc',100000)
  expected=load_text('src/canon.inc',100000)
  if(len(actual)==0.or.len(actual)/=len(expected).or.actual/=expected)error stop 'Canon press mismatch'
  print '(a)','PASS 1,956 attacks / 180 cards / exact Canon press run'
contains
  integer function grid(ms)
    integer ms
    grid=nint(nint(ms*55.d0*16/60000)*1000.d0/15)
  end function
end program
