! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Render the app icon and the manual illustrations with the game itself.
program prints
  use display
  use controller
  implicit none
  integer i,j,x,y,w
  writing=.false.
  call loadrm(1)
  clock60=73
  call paint
  call ppm('build/title.ppm',0,0,512,288,2)
  ! Header art, separate from the unaltered screen captures.
  call racks(clock60,1)
  call logo(15,18)
  call instrument(321,16,clock60,1,milk,paper,slate,teal)
  call box(409,140,65,11,slate)
  call leds(418,144,10,clock60,mint)
  call panel_box(305,151,198,19,milk,sand,brown)
  call leds(311,157,10,clock60,ink)
  call stamp(446,157,'UNIT 06',1,ink)
  call bot(402,152,3,-1,0,clock60,mint)
  call glint(355,111,4,lemon)
  call glint(447,127,2,milk)
  call ppm('build/banner.ppm',0,0,512,181,3)
  call show_screen(guide)
  call capture('guide')
  do i=1,12
     call start(i)
     ! Replay the real controller inputs as a player, without a profile.
     call route(i)
     if(i==6) then
        call bay_index
        call capture('select')
     endif
  enddo
  call start(8)
  hit(kh)=.true.
  do i=1,340
     call step_game
  enddo
  call capture('solution')
  call start(1)
  call key_event(kr,.true.,.false.,1000000000_8)
  do i=1,28
     call step_game(1000000000_8+i*16666667_8)
  enddo
  call capture('reset')
  call key_event(kr,.false.,.false.,1470000000_8)
  pic=deep
  call panel_box(2,2,124,124,milk,paper,sand)
  call panel_box(7,7,114,114,steelc,slate,ink)
  call box(10,10,108,12,orange)
  do i=0,13
     call box(13+i*7,12,4,7,ink)
  enddo
  call glow(64,73,52,teal,155)
  call bot(64,119,4,1,0,0,mint)
  call glint(108,42,6,lemon)
  call glint(18,78,3,milk)
  call ppm('build/icon.ppm',0,0,128,128,8)
contains
  subroutine capture(name)
    character(*) name
    call paint
    call ppm('build/'//name//'.ppm',0,0,512,288,2)
  end subroutine
  subroutine route(n)
    integer n,run,mask,t
    do run=offset(n),offset(n+1)-1
       mask=mod(records(run),16)
       do t=1,records(run)/16
          held(left)=mod(mask,4)==0
          held(right)=mod(mask,4)==2
          held(space)=btest(mask,2)
          hit(ke)=btest(mask,3)
          call step_game
          if(n==1.and.ticks==138) call capture('early')
          if(n==12.and.ticks==320) call capture('room')
       enddo
    enddo
    held=.false.
    if(view/=cleared.or.tube/=1) error stop 'Capture route failed'
  end subroutine
  subroutine ppm(file,x0,y0,n,m,s)
    character(*) file
    integer x0,y0,n,m,s
    character(30) header
    character(3) row(n*s)
    integer k
    open(10,file=file,access='stream',form='unformatted',status='replace')
    write(header,'(i0,1x,i0)') n*s,m*s
    write(10) 'P6'//achar(10)//trim(header)//achar(10)//'255'//achar(10)
    do y=y0,y0+m-1
       do x=x0,x0+n-1
          k=pic(x,y)
          j=(x-x0)*s
          row(j+1:j+s)=char(ibits(k,16,8))//char(ibits(k,8,8))//char(ibits(k,0,8))
       enddo
       do w=1,s
          write(10) row
       enddo
    enddo
    close(10)
  end subroutine
end program
