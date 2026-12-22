! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
module playfield
  use schematic
  use bindings
  use projects, only:print_tips
  use recordings,only:station,film_ops,film_count,film
  implicit none
contains
  include 'cabinets.inc'
  subroutine platform(x,y,w,kind)
    integer x,y,w,kind,i,u,c,shade,d
    logical active
    select case(kind)
    case(1,4,5)
       call soft(x-1,y-1,w+2,18,ink)
       call box(x,y,w,14,blue)
       call box(x,y,w,3,paper)
       call box(x,y,w,1,milk)
       call box(x,y+3,w,2,sand)
       call box(x,y+5,w,1,ink)
       do i=0,w-16,16
          u=x+i
          call box(u+1,y+7,14,6,slate)
          call box(u+1,y+13,14,1,steelc)
          call box(u+3,y+9,2,2,frost)
          call box(u+7,y+9,6,1,ink)
          call box(u+7,y+11,6,1,ink)
          call box(u+15,y+1,1,4,brown)
       enddo
       call box(x+1,y+7,2,6,orange)
       call box(x+w-3,y+7,2,6,orange)
       if(kind==1) return
       call box(x,y,w,6,ink)
       d=merge(1,-1,kind==4)
       do i=0,w-1
          if(modulo(i-ticks*d,8)<5) call box(x+i,y,1,3,gold)
       enddo
       do i=0,w-16,16
          call box(x+i,y+5,16,9,deep)
             call line(x+i+7-2*d,y+6,x+i+7+d,y+9,peach)
             call line(x+i+7-2*d,y+12,x+i+7+d,y+9,peach)
             call line(x+i+11-2*d,y+6,x+i+11+d,y+9,peach)
             call line(x+i+11-2*d,y+12,x+i+11+d,y+9,peach)
       enddo
    case(2,3)
       active=kind==phase+1
       c=merge(mint,orange,kind==2); shade=merge(teal,rust,kind==2)
       if(active) then
          call soft(x-1,y-1,w+2,12,ink)
          call box(x,y,w,8,shade)
          call box(x,y,w,3,c)
          call box(x,y,w,1,merge(ice,peach,kind==2))
          do i=3,w-4,6
             call line(x+i,y+4,x+i-3,y+7,c)
          enddo
       else
          do i=0,w-4,6
             call box(x+i,y,4,1,c)
             call box(x+i,y+7,3,1,shade)
          enddo
          call box(x,y,1,8,c)
          call box(x+w-1,y,1,8,c)
       endif
       call soft(x+w/2-6,y+1,13,11,ink)
       call stamp(x+w/2-2,y+3,merge('A','B',kind==2),1,c)
    end select
  end subroutine
  subroutine elevator(i)
    integer i,x,y,u,v,w
    call shuttle(i,ticks,x,y)
    x=x/16-scrollx; y=y/16-scrolly; w=lw(i)/16
    do u=min(lx(i),lx2(i))/16-scrollx,max(lx(i),lx2(i))/16-scrollx,6
       do v=min(ly(i),ly2(i))/16-scrolly,max(ly(i),ly2(i))/16-scrolly,6
          call box(u+w/2-1,v+4,2,2,steelc)
       enddo
    enddo
    call soft(x-1,y-1,w+2,13,ink)
    call box(x,y,w,2,ice)
    call box(x,y+2,w,3,sky)
    call box(x+1,y+5,w-2,5,sea)
    do u=5,w-5,8
       call box(x+u,y+6,3,3,ink)
       call box(x+u,y+6,2,1,sky)
    enddo
    call box(x+5,y+10,9,3,ink)
    call box(x+w-14,y+10,9,3,ink)
    call box(x+6,y+12,7,1,sky)
    call box(x+w-13,y+12,7,1,sky)
  end subroutine
  subroutine door
    integer x,y,c,i
    logical powered
    x=ex/16-scrollx; y=ey/16-scrolly
    powered=ready()
    if(fx_lit.and..not.previewing)call fx_spill(x,y-25,merge(mint,red,powered),13)
    c=merge(mint,red,powered)
    call soft(x-16,y-38,32,39,ink)
    call soft(x-14,y-36,28,36,steelc)
    call soft(x-12,y-35,24,35,slate)
    call box(x-10,y-24,20,24,ink)
    call box(x-10,y-35,20,10,ink)
    call center(x,y-34,'OUT',1,c)
    if(powered) then
       call box(x-10,y-24,20,24,teal)
       call box(x-8,y-22,16,22,deep)
       do i=0,2
          call box(x-6,y-5-i*8+mod(ticks/5,6),12,1,teal)
       enddo
       call stamp(x-4,y-16,'>>',1,ice)
       call glow(x,y-13,23,mint,31)
    else
       do i=0,5
          call box(x-9,y-23+i*4,18,3,blue)
       enddo
       call box(x-9,y-15,18,6,ink)
       call box(x-5,y-13,10,2,red)
    endif
    call box(x-14,y-24,2,19,c)
    call box(x+12,y-24,2,19,c)
  end subroutine
  subroutine circuits
    integer i,j,x,y,u,v,c,k
    do i=1,nf
       x=fx(i)/16-scrollx; y=fy(i)/16-scrolly; v=fy2(i)/16-scrolly
       if(danger()) then
          if(fx_lit.and..not.previewing.and.abs(x)<544)then
             do j=max(y,-32),min(v,320),8
                call fx_spill(x,j,red,9)
             enddo
          endif
          call box(x-2,y,5,v-y,berry)
          call box(x-1,y,3,v-y,red)
          call box(x,y,1,v-y,peach)
          do j=y+mod(ticks,17),v,17
             call box(x-2,j,5,2,milk)
          enddo
       endif
       do j=y,v,v-y
          call soft(x-8,j-5,16,9,ink)
          call box(x-6,j-3,12,5,steelc)
          call box(x-4,j-2,8,3,merge(red,mint,danger()))
       enddo
    enddo
    do i=1,nr
       x=rx(i)/16-scrollx; y=ry(i)/16-scrolly
       c=merge(lilac,mint,lit(i)==0)
       call glow(x,y-11,20,c,38)
       call soft(x-9,y-21,19,21,ink)
       call frame(x-7,y-19,15,19,c)
       call box(x-6,y-18,13,17,merge(plum,teal,lit(i)==0))
       if(lit(i)==0) then
          do j=0,3
             call line(x+j,y-17,x-4+j,y-10,milk)
             call line(x-j,y-4,x+4-j,y-11,milk)
          enddo
       else
          call box(x-3,y-13,7,7,ice)
       endif
    enddo
    do i=1,nb
       x=padx(i)/16-scrollx; y=pady(i)/16-scrolly
       c=merge(mint,gold,any(plug==i))
       call box(x-10,y-3,21,6,ink)
       call box(x-9,y-2,19,3,c)
       if(.not.any(plug==i)) then
          u=mod(ticks/12,3)
          do j=-1,1
             call line(x-4,y-12+u+j,x,y-8+u+j,c)
             call line(x+4,y-12+u+j,x,y-8+u+j,c)
          enddo
       endif
    enddo
    do i=1,nb
       x=bx(i)/16-scrollx; y=by(i)/16-scrolly
       c=merge(mint,gold,plug(i)/=0)
       call soft(x-8,y-15,16,15,ink)
       call box(x-7,y-14,14,13,merge(teal,brown,plug(i)/=0))
       call frame(x-7,y-14,14,13,c)
       call box(x-5,y-12,10,9,ink)
       do j=0,2
          call box(x-3+3*j,y-11,2,7,c)
       enddo
       if(plug(i)/=0) call glow(x,y-7,14,mint,37)
    enddo
    u=nint(2*sin(.073*ticks))
    if(phase==0) then
       x=cx/16-scrollx; y=cy/16-scrolly+u
       call glow(x,y,24,gold,54)
       call card(x,y,1)
       call glint(x+11,y-6,1+mod(ticks/11,3),lemon)
    endif
    x=tx/16-scrollx; y=ty/16-scrolly-u
    if(tube==0) then
       call glow(x,y,17,peach,40)
       if(fx_lit.and..not.previewing)call fx_spill(x,y,peach,32)
       call valve(x,y)
       call glint(x-7,y-6,mod(ticks/12,3),milk)
    else if(ticks-spark<25) then
       call center(x,y-(ticks-spark)/2,'+1',1,lemon)
    endif
    if(.not.has_unit)return
    x=px/16-scrollx; y=py/16-scrolly
    if(fx_lit.and.dead==0)call fx_spill(x,y-15,ice,9)
    k=0
    if(abs(vx)>0) k=1
    if(contact==1) k=3
    if(ground==0) k=2
    if(won==1) k=4
    c=merge(peach,ice,phase==2)
    if(trail>0) call glow(x,y-12,28,c,trail*6)
    if(ground/=0) call box(x-9,y-1,18,1,ink)
    if(dead==0) call bot(x,y,1,face,k,merge(stepno/24,ticks,k==1.or.k==3),c)
    if(dead==1.or.flash>0.or.trail>0) then
       k=12-max(flash,trail)
       if(dead==1) k=error_time*2
       do j=0,9
          u=nint((10+k)*sin(j*.62832))
          v=nint((8+k)*cos(j*.62832))
          call box(x+u,y-10+v,2,2,merge(red,c,dead==1))
       enddo
    endif
  end subroutine
  subroutine hud
    integer i,x,c
    character(58) msg
    call box(0,0,512,27,ink)
    call box(0,26,512,1,steelc)
    call soft(6,5,32,16,orange)
    call center(22,9,merge('DD',two(room),custom),1,ink)
    call stamp(46,9,label(:20),1,milk)
    x=182
    if(phase==0) then
       call frame(x-8,8,16,10,steelc)
       call stamp(x+14,9,'KEY',1,frost)
    else
       call card(x,13,1)
       call stamp(x+14,9,merge('A','B',phase==1),1,merge(mint,orange,phase==1))
    endif
    x=233
    do i=1,nb
       c=merge(mint,gold,plug(i)/=0)
       call frame(x,7,12,12,c)
       if(plug(i)/=0) call box(x+3,10,6,6,c)
       x=x+17
    enddo
    do i=1,nr
       c=merge(mint,lilac,lit(i)/=0)
       call disk(x+5,13,6,c)
       if(lit(i)==0) call disk(x+5,13,4,ink)
       x=x+17
    enddo
    call valve(306,12)
    call stamp(318,9,merge('1/1','0/1',tube==1),1,merge(lemon,frost,tube==1))
    call stamp(358,9,watch(merge(ticks,elapsed,replay>0)),1,paper)
    call stamp(434,9,cap(ctx_play,7,6)//' PAUSE',1,frost)
    call box(0,259,512,29,ink)
    call box(0,260,512,1,blue)
    msg=hint
    if(phase/=0.and.room==1) msg='VACUUM TUBES ARE OPTIONAL   HOLD SPACE FOR HIGH JUMPS'
    if(phase==0.and.(room==2.or.room==3)) msg='FIND THE GOLD CARD TO POWER THE STRIPED RAILS'
    if(phase/=0.and.room==2)msg='JUMP UP THROUGH RAILS   LAND ON TOP   E SWAPS A / B'
    if(ready().and.room>=4) msg='CIRCUIT LIVE   REACH THE GREEN EXIT'
    if(phase/=0.and.room==6) msg='RIDE UP   SWAP RAILS WITH E AFTER YOU JUMP'
    if(room==9.and.ready()) msg='JUMP FROM A PARKED CORE TO REACH THE B RAIL'
    if(room==12.and.phase>0.and..not.ready()) msg='PARK BOTH CORES AND TOUCH THE RELAY ON THE B RAIL'
    if(.not.ready().and.abs(px-ex)<270.and.abs(py-ey)<270) msg='OUT LOCKED   CHECK THE UNLIT SYMBOLS ABOVE'
    if(rewinding>0) msg='<<  REWINDING MEMORY'
    if(dead/=0) msg='SIGNAL LOST    REWINDING TO THE LAST SAFE STEP'
    if(custom.and.dead==0.and.rewinding==0) then
       msg='COLLECT THE KEY CARD AND OPEN OUT'
       if(allocated(freight%bin))then
          call box(439,3,73,20,teal)
          call center(475,9,cap(ctx_play,5,5)//' PAPER',1,milk)
       endif
       if(ready()) msg='CIRCUIT LIVE   REACH THE GREEN EXIT'
       if(rack%n>0) then
          msg='E SWITCH   L VIEW   Z REWIND'
          if(hint/='') msg=hint
          do i=1,rack%n
             if(any(rack%c(i)%k==[g_key,g_button]).and.within_reach(rack%c(i))) msg='E   OPERATE SWITCH'
          enddo
       endif
       if(testing) msg='F5 EDIT    Z REWIND'
    endif
    if(wide_world.and.rewind_slots<900.and.ticks<180.and.dead==0)then
       write(msg,'(a,i0,a)')'LARGE CIRCUIT   REWIND LIMITED TO ',rewind_slots,' TICKS'
    endif
    if(wide_world.and.station%id>0)then
       if(ticks-station%state(21)<90)msg='CHECKPOINT STORED   Z REWINDS TO THIS FLAG'
       if(dead/=0)msg='SIGNAL LOST    RETURNING TO CHECKPOINT'
    endif
    if(adapted(ctx_play).and.dead==0.and.rewinding==0)then
       if(room==1.and..not.custom)msg=cap(ctx_play,3,8)//' JUMP   '//cap(ctx_play,4,8)//' SWAP   '//cap(ctx_play,6,8)//' REWIND'
       if(room==2.and.phase/=0.and..not.custom)msg='LAND ON TOP   '//cap(ctx_play,4,8)//' SWAPS A / B'
       if(room==6.and.phase/=0.and..not.custom)msg='RIDE UP   '//cap(ctx_play,4,8)//' SWAP AFTER YOU JUMP'
       if(index(msg,'E   OPERATE')>0.or.index(msg,'E SWITCH')>0)msg=cap(ctx_play,4,8)//' OPERATE   '//&
            cap(ctx_play,8,8)//' VIEW    '//cap(ctx_play,6,8)//' REWIND'
       ! Substitute controls only on known hints. Keep puzzle clues and
       ! arbitrary creator text intact, including strings starting with B.
       select case(findloc(print_tips,msg,dim=1))
       case(1)
          msg=cap(ctx_play,5,8)//' TAKE CARD. CARRY IT RIGHT. LOAD READER.'
       case(2)
          msg=cap(ctx_play,5,8)//' PUNCH 12 AND 0 IN COLUMN 1. LOAD READER.'
       case(3)
          msg=cap(ctx_play,4,8)//' STEP ONE COLUMN. LIGHT LAMP ONE.'
       case(4)
          msg='FEED 12 BEFORE 11. '//cap(ctx_play,5,8)//' REORDER STACK.'
       case(5)
          msg='SEND ONE TO EACH BIN. '//cap(ctx_play,4,8)//' DIVERT / EJECT / LOAD'
       case(6)
          msg=cap(ctx_play,4,8)//' PUNCH. CARRY COPY TO READER.'
       case(7)
          msg=cap(ctx_play,5,8)//' SPLICE LOOP. HOLD POWER THROUGH THE JOIN.'
       end select
       if(testing)msg=cap(ctx_play,11,8)//' EDIT   '//cap(ctx_play,6,8)//' REWIND'
       if(index(msg,'CHECKPOINT STORED')==1)msg='CHECKPOINT STORED   '//cap(ctx_play,6,8)//' REWIND'
    endif
    call stamp(10,271,screen_hint(msg),1,merge(peach,paper,dead/=0))
    if(adapted(ctx_play))then
       call box(350,264,162,21,ink)
       call stamp(354,271,cap(ctx_play,10,5)//' RESET',1,frost)
       call stamp(429,271,cap(ctx_play,9,7)//' WATCH',1,mint)
    else
       call stamp(358,271,'HOLD R RESET',1,frost)
       call stamp(435,271,'H SOLUTION',1,frost)
    endif
    if(custom.and..not.has_prize) call box(296,1,55,24,ink)
    if(watching) then
       call box(0,263,512,24,ink)
       call stamp(9,271,merge('PAUSED  ','PLAYBACK',freeze),1,gold)
       call stamp(62,271,merge('0.5X',two(speed)//'X ',speed==0),1,ice)
       if(adapted(ctx_film))then
          call stamp(97,271,cap(ctx_film,3,6)//' PAUSE  '//cap(ctx_film,7,6)//' STEP  '//cap(ctx_film,5,6)//&
               ' KEYS  '//cap(ctx_film,6,6)//' RETRY  '//cap(ctx_film,4,6)//' BACK',1,mint)
       else
       call stamp(97,271,'SPACE PAUSE  ARROWS SPEED  . STEP  I KEYS  R RESTART  ESC BACK',1,mint)
       endif
       if(computer_film.or.failed_film.or.show_input) then
          call box(0,0,512,26,ink)
          call stamp(9,9,merge('COMPUTER SOLUTION','RECORDED PLAYBACK',computer_film),1,gold)
          if(failed_film) call stamp(126,9,'FAILED TAPE',1,red)
          if(show_input) then
             call stamp(210,9,'LEFT',1,merge(milk,blue,mod(walkmask,4)==0))
             call stamp(246,9,'RIGHT',1,merge(milk,blue,mod(walkmask,4)==2))
             call stamp(288,9,'JUMP',1,merge(milk,blue,btest(walkmask,2)))
             call stamp(324,9,'SWAP',1,merge(orange,blue,btest(walkmask,3)))
             if(walkmask==15) call stamp(364,9,'REWIND',1,sky)
          endif
          call stamp(444,9,watch(watch_at),1,paper)
       endif
       if(allocated(film_ops).and.film_count>0.and.watch_at>0)then
          if(index(film(max(1,watch_at-55):watch_at),'3')>0)then
             associate(op=>film_ops(film_count))
               msg='PAPER  /  HANDLE STOCK'
               select case(op%op)
               case(op_take)
                  msg='B  /  TAKE TO BAG'
                  if(op%b<=freight%base)msg='B  /  PUT IN TRAY'
               case(op_hole)
                  write(msg,'(a,i0,a,i0)')'PUNCH COLUMN ',op%col,'   DECIMAL ',op%value
               case(op_feed)
                  msg='B  /  LOAD NEXT CARD'
               case(op_loop)
                  msg='B  /  JOIN OR OPEN LOOP'
               case(op_reverse)
                  msg='B  /  REVERSE STACK'
               case(op_out)
                  msg='B  /  EJECT'
               end select
               call soft(137,30,238,15,ink)
               call center(256,34,msg,1,lemon)
             end associate
          endif
       endif
    else if(replay>0) then
       call box(0,263,512,24,ink)
       call stamp(9,271,'PLAYBACK',1,gold)
       call stamp(92,271,'LEFT',1,merge(milk,blue,mod(walkmask,4)==0))
       call stamp(131,271,'RIGHT',1,merge(milk,blue,mod(walkmask,4)==2))
       call stamp(184,271,'JUMP',1,merge(milk,blue,btest(walkmask,2)))
       call stamp(227,271,'SWAP',1,merge(orange,blue,trail>0))
       call stamp(348,271,cap(ctx_film,4,7)//' BACK TO YOUR RUN',1,mint)
    endif
    if(replay==0) call box(0,258,512*available/size(tape,2),2,sky)
  end subroutine
  subroutine flag_icon(x,y,banked)
    integer x,y,c
    logical banked
    c=merge(mint,orange,banked)
    call box(x-3,y+14,9,2,steelc);call box(x,y,2,15,paper)
    call box(x+2,y,10,8,ink);call box(x+2,y+1,9,6,c)
    call box(x+4,y+2,2,3,ink);call box(x+8,y+2,1,3,ink)
    call box(x-1,y-2,4,3,lemon)
  end subroutine
  subroutine level
    integer x,y,i,w,k,t,leftmost,last,toprow,bottomrow,u,v
    t=ticks
    if(.not.previewing)then
       scrollx=max(0,min(px/16-256,16*columns-512));scrolly=0
       if(wide_world)then
          scrollx=px/16-256;scrolly=py/16-166
          if(edges(3)-edges(1)>=31)scrollx=max(edges(1)*16,min(scrollx,(edges(3)+1)*16-512))
          if(edges(4)-edges(2)>=13)scrolly=max(edges(2)*16-32,min(scrolly,(edges(4)+1)*16-256))
       endif
    endif
    call racks(t,wall)
    do i=1,nd
       x=dxwall(i)*16+8-scrollx; y=dywall(i)*16+8-scrolly
       if(dwtype(i)==15) then
          call soft(x-6,y-6,13,13,ink)
          if(fx_lit.and..not.previewing)call fx_spill(x,y,mint,24)
          call disk(x,y,4,mint)
          call glow(x,y,16,mint,68)
       else
          call reel(x,y,8,clock60,1,frost,blue,deep)
       endif
    enddo
    if(.not.wide_world)then
    call box(0,250,512,10,berry)
    do i=0,511
       y=251+nint(1.5*sin(.19*i+.18*t)+sin(.31*i-.15*t))
       call box(i,y,1,259-y,red)
       call box(i,y,1,2,peach)
       if(mod(i*59+t/3,97)<2) call dot(i,y-2-mod(i+t/4,6),orange)
    enddo
    endif
    call door
    leftmost=0; last=columns;toprow=0;bottomrow=15
    if(wide_world)then
       leftmost=cell_of(scrollx*16)-1;last=leftmost+36
       toprow=cell_of(scrolly*16)-1;bottomrow=toprow+21
       do y=toprow,bottomrow
          do x=leftmost,last-1
             k=query(flags,x,y)
             if(k==0)cycle
             u=x*16-scrollx+6;v=y*16-scrolly
             if(fx_lit.and..not.previewing)call fx_spill(u,v-8,mint,14)
             call flag_icon(u,v,k==station%id.and..not.previewing)
          enddo
       enddo
    endif
    do y=toprow,bottomrow
       x=leftmost
       do while(x<last)
          k=material(x,y); w=1
          do while(x+w<last)
             if(material(x+w,y)/=k)exit
             w=w+1
          enddo
          if(k/=0) call platform(x*16-scrollx,y*16-scrolly,w*16,k)
          x=x+w
       enddo
    enddo
    do i=1,nl
       call elevator(i)
    enddo
    if(rack%n>0.and..not.previewing) call loom(8-scrollx,8-scrolly,16,layer,0)
    if(allocated(freight%bin).and..not.previewing.and.layer/=2)call paper_cabinets
    call circuits
    if(previewing) return
    if(rewinding>0.and.replay==0) then
       do y=30,257,4
          do x=0,511
             pic(x,y)=mix(pic(x,y),sky,55)
          enddo
       enddo
    endif
    call hud
  end subroutine
end module
