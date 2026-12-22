! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  ! All these machines are ordinary editable patch records.
  subroutine print_sample(b,id)
    type(layout),intent(out) :: b
    integer id,i,j,n,v
    type(bundle) s,t
    b%info%name=press_names(id);b%info%author='UNIT 06';b%info%tags='PAPER'
    b%info%note=press_tips(id);b%style=mod(id-1,4)+1
    associate(r=>b%wiring)
      r%bench=.true.;r%wide=.true.
      select case(id)
      case(1:3,7,9)
         n=merge(12,8,id<7)
         call put_chip(r,merge(g_reader,g_tread,id<7),6,9,12)
         if(id<7)then
            s=blank_pack(card_form,1)
            s%title='NIGHT TRAFFIC'
            do i=1,80
               v=ishft(1,mod(i-1,12))+ishft(1,11-mod(i-1,12))
               if(id==2)v=merge(1,merge(2,4,mod(i-1,20)<12),mod(i-1,20)<9)
               if(id==3)v=i-1
               call imprint(s,1,i,v)
            enddo
            call connect(r,1,1,1,5)
         else
            s=blank_pack(loops,16);s%title='CHASE LIGHTS'
            do i=1,16
               call imprint(s,1,i,ishft(1,min(i-1,16-i)))
            enddo
         endif
         call seed_stock(r,1,2,s)
         if(id==3)then
            do j=0,2
               call put_chip(r,g_digit,19-4*j,9)
               do i=1,4
                  call connect(r,1,r%n,i,i,i+4*j)
               enddo
            enddo
         else if(id==2)then
            do i=1,3
               call put_chip(r,g_rgb,16,3+3*i)
               call connect(r,1,r%n,merge(2,1,i==3),i,i)
               if(i==2)call connect(r,1,r%n,2,2,2)
            enddo
         else
            do i=1,n
               call put_chip(r,merge(g_lamp,g_panel,id/=9),17,9-n/2+i-1)
               call connect(r,1,r%n,1,1+mod(i-1,4),i)
               if(id==9)then
                  call put_chip(r,g_tone,21,9-n/2+i-1,165+33*i)
                  call connect(r,1,r%n,1,1+mod(i-1,4),i)
               endif
            enddo
         endif
      case(4:6)
         call put_chip(r,g_reader,4,9,merge(3,6,id==5))
         s=blank_pack(card_form,4);s%title='INCOMING MAIL'
         do j=1,4
            do i=1,80
               call imprint(s,j,i,mod(j*5+i*66,4096))
            enddo
         enddo
         call seed_stock(r,1,1,s)
         if(id==5)then
            call put_chip(r,g_bin,19,5);call put_chip(r,g_bin,19,13)
            call connect(r,1,1,5,3,1)
            call connect(r,1,2,1,5,1);call connect(r,1,3,1,5,2)
            do j=1,2
               call put_chip(r,g_digit,11,5+8*(j-1))
               do i=1,4
                  call connect(r,1,r%n,i,i,i+4*(j-1))
               enddo
            enddo
         else
            call put_chip(r,g_punch,22,9,6)
            call seed_stock(r,2,1,blank_pack(card_form,4))
            do i=1,12
               if(id==6)then
                  call put_chip(r,g_not,13,i+2)
                  call connect(r,1,r%n,1,1+mod(i-1,4),i)
                  call connect(r,r%n,2,6+i,1+mod(i-1,4))
               else
                  call connect(r,1,2,6+i,1+mod(i-1,4),i)
               endif
            enddo
         endif
      case(8)
         call put_chip(r,g_tpunch,11,8,6)
         call put_chip(r,g_tread,17,8,12)
         call seed_stock(r,1,2,blank_pack(reels,64))
         call connect(r,1,2,1,5,1)
         do i=1,8
            call put_chip(r,g_clock,4,i+4,6*(i+1),3*i)
            call connect(r,r%n,1,i+6,1+mod(i,4))
            call put_chip(r,g_lamp,23,i+4)
            call connect(r,2,r%n,1,1+mod(i,4),i)
         enddo
      case(10)
         ! Two independent transports, a bitwise mixer, a paper record
         ! of its output, two digit monitors and a duplex signal lamp.
         call put_chip(r,g_reader,3,5,10)
         call put_chip(r,g_tread,3,12,10)
         call put_chip(r,g_tpunch,21,9,10)
         call put_chip(r,g_digit,16,5);call put_chip(r,g_digit,16,12)
         s=blank_pack(card_form,1);t=blank_pack(loops,8)
         do i=1,80
            call imprint(s,1,i,3*i)
         enddo
         do i=1,8
            call imprint(t,1,i,2**(i-1))
         enddo
         call seed_stock(r,1,2,s);call seed_stock(r,2,2,t)
         call seed_stock(r,3,2,blank_pack(reels,80))
         do i=1,8
            call put_chip(r,g_xor,10,i+4)
            call connect(r,1,r%n,1,1,i);call connect(r,2,r%n,2,3,i)
            call connect(r,r%n,3,6+i,4)
            call connect(r,r%n,4+(i-1)/4,mod(i-1,4)+1,2)
         enddo
         call put_chip(r,g_rgb,26,9)
         do i=1,3
            call connect(r,5+i,r%n,i,i)
         enddo
      end select
    end associate
  end subroutine

  subroutine press_bay(b,id)
    type(layout),intent(out) :: b
    integer id,i,j,k,x,p,rise,lo,hi
    type(bundle) s,t
    b%info%name=print_names(id);b%info%author='UNIT 06';b%info%tags='PAPER PROGRAMMING'
    b%info%note=print_tips(id);b%style=mod(id-1,4)+1
    b%width=merge(48,32,id==8.or.id==6)
    lo=gap_at(id);hi=lo+8
    do i=0,b%width-1
       if(i<lo.or.i>hi)then
          j=1
          if(id==6.and.i>=12.and.i<=17)j=4
          if(id==8.and.i>=6.and.i<=25.and.mod(i,5)==0)j=5
          call add_part(b,component(0,j,i,15))
       endif
    enddo
    call add_part(b,component(0,robot,2,14))
    call add_part(b,component(0,punch,merge(5,4,id==5),14))
    x=b%width-8
    do i=x,x+2
       call add_part(b,component(0,1,i,13))
    enddo
    call add_part(b,component(0,bonus,x,11))
    if(id==8.or.id==4)then
       do i=0,b%width-11
          if(id==8.and.i>=12.and.i<=15)cycle
          call add_part(b,component(0,merge(5,1,id==4.and.i>5.and.i<17),i,10))
       enddo
       call add_part(b,component(0,outlet,2,9))
       if(id==8)then
          call add_part(b,component(0,switch,29,9))
          call add_part(b,component(0,laser,6,6,4))
       endif
    else
       rise=merge(2,0,id==2.or.id==5.or.id==7)
       if(rise/=0)then
          do i=b%width-5,b%width-1
             call add_part(b,component(0,1,i,13))
          enddo
       endif
       call add_part(b,component(0,outlet,b%width-3,14-rise))
    endif
    call add_part(b,component(0,16,3,5))
    call add_part(b,component(0,16,b%width-4,5))
    associate(r=>b%wiring)
      s=blank_pack(card_form,1);s%title='NIGHT SHIFT'
      select case(id)
      case(1)
         call put_chip(r,g_bin,2,14)
         call imprint(s,1,1,1);call seed_stock(r,1,1,s)
         call put_chip(r,g_reader,9,14)
         p=2
      case(2)
         call put_chip(r,g_press,2,14)
         call put_chip(r,g_reader,9,14)
         call seed_stock(r,0,1,blank_pack(card_form,1))
         call put_chip(r,g_and,12,7)
         call connect(r,2,3,1,1,1);call connect(r,2,3,2,3,3)
         p=3
      case(3)
         call put_chip(r,g_reader,8,14,initial=1)
         call imprint(s,1,1,8);call imprint(s,1,2,4);call imprint(s,1,3,1)
         call seed_stock(r,1,2,s)
         call put_chip(r,g_button,6,14);call connect(r,2,1)
         do i=1,4
            call put_chip(r,g_lamp,8+2*i,7);call connect(r,1,r%n,1,i,i)
         enddo
         call put_chip(r,g_button,4,14);call connect(r,r%n,1,2)
         p=1
      case(4)
         s=blank_pack(card_form,2);s%title='LIFT ORDERS'
         call imprint(s,1,1,2);call imprint(s,2,1,1)
         call seed_stock(r,0,1,s)
         call put_chip(r,g_reader,8,14)
         call put_chip(r,g_sr,11,12);call connect(r,1,2)
         call put_chip(r,g_and,14,12);call connect(r,2,3);call connect(r,1,3,2,3,2)
         p=3
      case(5)
         call put_chip(r,g_reader,9,14,initial=1)
         call put_chip(r,g_bin,14,6,initial=1)
         call put_chip(r,g_bin,19,6,initial=1)
         call imprint(s,1,1,1);call seed_stock(r,1,2,s)
         call seed_stock(r,1,1,blank_pack(card_form,1))
         call put_chip(r,g_key,6,14)
         call put_chip(r,g_button,10,14)
         call put_chip(r,g_button,12,14)
         call connect(r,4,1,5);call connect(r,5,1,4);call connect(r,6,1,3)
         call connect(r,1,2,1,5,1);call connect(r,1,3,1,5,2)
         call put_chip(r,g_nor,16,9)
         call connect(r,2,7,1,1,16);call connect(r,3,7,2,2,16)
         p=7
      case(6,8)
         call put_chip(r,g_reader,4,13,initial=1)
         call imprint(s,1,1,merge(4,3,id==6));call seed_stock(r,1,2,s)
         call put_chip(r,g_punch,9,14)
         call seed_stock(r,2,2,blank_pack(card_form,1))
         call put_chip(r,g_button,7,14);call connect(r,3,2,6)
         call connect(r,1,2,7,3,merge(3,2,id==6))
         call put_chip(r,g_reader,merge(20,25,id==6),14)
         p=4
         if(id==8)then
            call put_chip(r,g_tread,17,14,12)
            t=blank_pack(reels,8);t%title='LIFT DRIVE'
            call imprint(t,1,3,1);call imprint(t,1,4,1)
            call seed_stock(r,0,1,t)
            call put_chip(r,g_press,13,14)
            call put_chip(r,g_and,27,12)
            call connect(r,4,7);call connect(r,5,7,2,3)
            call put_chip(r,g_sr,29,12)
            call connect(r,7,8);p=8
         endif
         call put_chip(r,g_lamp,12,8)
         call connect(r,1,r%n,1,3,merge(3,2,id==6))
      case(7)
         call put_chip(r,g_press,2,14)
         call put_chip(r,g_tread,10,14,16)
         t=blank_pack(reels,8);t%title='SHIFT WHISTLE'
         call imprint(t,1,7,1);call imprint(t,1,8,1);call imprint(t,1,1,1)
         call imprint(t,1,2,2);call imprint(t,1,3,4);call imprint(t,1,4,8)
         call imprint(t,1,5,4);call imprint(t,1,6,2)
         call seed_stock(r,0,1,t)
         call put_chip(r,g_timer,14,7,36)
         call connect(r,2,3)
         call put_chip(r,g_sr,17,7);call connect(r,3,4)
         p=4
      end select
      ! Each installation drives its own machinery. All locks use ordinary nets.
      call put_chip(r,g_joint,lo,12);k=r%n
      call connect(r,p,k)
      do i=lo,hi
         if(id==3.or.id==5)then
            call put_chip(r,g_belt,i,15)
         else
            if(id==6.and.i>=lo+2.and.i<=lo+5)cycle
            if(id==7.and.i>=lo+3.and.i<=lo+5)cycle
            call put_chip(r,g_bridge,i,15)
         endif
         call connect(r,k,r%n,1,3,bend=1)
      enddo
      if(id==3.or.id==5)then
         do i=11,14
            call put_chip(r,g_door,lo+3,i)
            call connect(r,k,r%n,1,2)
         enddo
      endif
      if(id==7)then
         do i=1,3
            call put_chip(r,g_lamp,18+2*i,5)
            call connect(r,2,r%n,1,i,i+1)
         enddo
      endif
      call put_chip(r,g_exit,b%width-3,6);call connect(r,k,r%n)
      call put_chip(r,g_lamp,hi,12);call connect(r,k,r%n)
    end associate
  end subroutine
  subroutine press_demo(p,id)
    type(page) p
    integer id,t,m,s,i,x,bag,stage,wait
    logical ok
    call install_layout(p%plan);call begin_tape
    hand_count=0;bag=freight%base+1;stage=0;wait=0
    select case(id)
    case(1)
       call act(op_take,1,bag)
    case(2)
       call act(op_hole,bag,bag,5)
    case(4)
       call act(op_reverse,bag,bag)
    case(7)
       call act(op_loop,bag,bag)
    end select
    do t=1,1050
       x=px/tile;m=2
       select case(id)
       case(1,2,7)
          if(stage==0.and.within_reach(rack%c(2)))then
             call act(op_take,bag,5);stage=1
             if(id==7)wait=170
          endif
       case(3)
          if(x==6.and.stage==0)then
             stage=1;wait=6
          endif
          if(wait==5.or.wait==2)m=10
       case(4)
          if(x==8.and.stage==0)then
             call act(op_take,bag,1);call act(op_feed,1,1);stage=1
          else if(stage==1.and.x==8)then
             call act(op_out,1,1);call act(op_feed,1,1);stage=2
          endif
       case(5)
          if(stage==3.or.stage==4)m=0
          if((stage==0.and.x==6).or.(stage==1.and.x==10).or.(stage==2.and.x==12).or.&
             (stage==4.and.x==6).or.(stage==5.and.x==10))then
             m=m+8;stage=stage+1
          else if(stage==3.and.x==8)then
             stage=4
          endif
       case(6,8)
          i=merge(bag,bag+1,id==6)
          if(x==7.and.stage==0)then
             m=10;stage=1
          else if(x==9.and.stage==1)then
             call act(op_take,5,i);stage=2
          else if(x==13.and.stage==2.and.id==8)then
             call act(op_loop,bag,bag);stage=3
          else if(x==17.and.stage==3)then
             call act(op_take,bag,14);stage=4
          else if(within_reach(rack%c(4)).and.stage<5)then
             call act(op_take,i,11);stage=5
             if(id==8)wait=100
          endif
       end select
       if(wait>0)then
          m=m-1;wait=wait-1
       endif
       i=p%plan%width-11
       if(px>=i*tile+160.and.px<(i+5)*tile)m=6
       if(id==6.and.x>=24.and.x<29)m=6
       if(id==7.and.x>=15.and.x<19)m=6
       if(id==4.or.id==8)then
          if(x>=i+4.and.stage<10)stage=10
          if(stage==10)then
             m=0
             if(ground/=0.and.x<=i+4)stage=11
          endif
          if(stage==11)m=merge(4,0,x>=i-1.or.(id==8.and.x>=12.and.x<=16))
       endif
       captured(elapsed+1:elapsed+1)=alphabet(m+1:m+1)
       call advance(m,s)
       if(won/=0.or.dead/=0)exit
    enddo
    if(won==0)return
    p%computer%keys=captured(:elapsed)
    if(hand_count>0)p%computer%events=hand_log(:hand_count)
    if(.not.check_route(p%plan,p%computer))p%computer=input_run()
  contains
    subroutine act(code,a,b,v)
      integer code,a,b
      integer,optional :: v
      type(handling) e
      e=handling(code,a,b,1,1)
      if(present(v))e%value=v
      ok=manual_frame(e,.true.)
    end subroutine
  end subroutine
