! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Controller recordings for the two playable tours use only legal inputs.
  subroutine tour(p,id)
    type(page),intent(out)::p
    integer id,x,y,i,j,t,m,e,d,k,n,o,h
    logical pressed(8)
    character(5000) keys
    associate(b=>p%plan,r=>p%plan%wiring)
      b%info%author='UNIT 06';r%wide=.true.
      select case(id)
      case(1)
         b%info%name='NIGHT SHIFT / FLOOR 08'
         b%info%note='WORK DOWN THE FLOORS. PRESS E AT EACH SWITCH TO RELEASE THE REMOTE LOCK.'
         b%style=3
         r%bounds=[-3,-20,34,52,16]
         call add_part(b,component(0,robot,1,-10))
         call add_part(b,component(0,punch,7,-10))
         call add_part(b,component(0,bonus,12,30))
         call add_part(b,component(0,outlet,3,46))
         do i=0,7
            y=-9+8*i;d=1-2*mod(i,2)
            do x=-3,34
               if(d==1.and.x>=29.or.d==-1.and.x<=2.and.i<7)cycle
               call add_part(b,component(0,merge(4+mod(i,2),1,x>12.and.x<21),x,y))
            enddo
            if(i>0)call add_part(b,component(0,flag_part,merge(5,26,d==1),y-1))
            call add_part(b,component(0,16,16,y-5))
            call put_chip(r,g_key,merge(9,22,d==1),y-1)
            j=r%n
            call put_chip(r,g_door,merge(25,6,d==1),y-1)
            call connect(r,j,j+1,ch=1+mod(i,4))
            call put_chip(r,g_lamp,merge(25,6,d==1),y-3)
            call connect(r,j,j+2,ch=1+mod(i,4),bend=1)
         enddo
         b%notes=[landmark(1,-10,1,-10,0,'ENTRY'),landmark(0,12,28,24,0,'TAPE LIBRARY'),&
              landmark(3,46,3,46,0,'DISPATCH')]
      case(2)
         b%info%name='CARRIER ASCENT'
         b%info%note='CLIMB THE GOLD STAIRS. HOLD JUMP. REST ON THE ORANGE FLAGS.'
         b%style=4
         call add_part(b,component(0,robot,-80,13))
         call add_part(b,component(0,punch,-78,13))
         do i=0,24
            x=-82+6*i;y=14-3*i
            do j=0,5
               call add_part(b,component(0,merge(1,2,mod(i,4)==0),x+j,y))
            enddo
            if(i>0.and.i<24.and.mod(i,4)==0)call add_part(b,component(0,flag_part,x+2,y-1))
            if(mod(i,2)==0)call add_part(b,component(0,15,x+3,y-5))
            call put_chip(r,g_clock,x,y+3,45,15,mod(4*i,45))
            call put_chip(r,g_lamp,x+3,y+3)
            call connect(r,r%n-1,r%n,ch=1+mod(i,4))
         enddo
         call add_part(b,component(0,bonus,53,-53))
         call add_part(b,component(0,outlet,66,-59))
         b%notes=[landmark(-80,13,-80,13,0,'FOOT'),landmark(66,-59,66,-59,0,'SUMMIT')]
      case(3,4)
         r%bench=.true.
         n=merge(2,12,id==3)
         b%info%name='COAST TO COAST'
         b%info%note='FLIP THE SWITCH AT WEST. USE MAP TO SEE THE EAST BANK.'
         if(id==4)then
            b%info%name='CLOCK DISTRICT'
            b%info%note='TWELVE CLOCKED BANKS. CHOOSE A DISTRICT FROM MAP THEN TRACE A DIGIT.'
         endif
         allocate(b%notes(n))
         do i=1,n
            x=-1000000+2000000*mod(i-1,2);y=8+((i-1)/2)*100000
            b%notes(i)=landmark(x,y,x,y,0,merge('WEST ','EAST ',mod(i,2)==1)//num((i+1)/2))
            if(id==3.and.i==1)then
               call put_chip(r,g_key,x-6,y)
               call put_chip(r,g_lamp,x+3,y)
               call connect(r,1,2)
               cycle
            endif
            do j=0,merge(0,7,id==3)
               h=y+8*j;o=r%n
               call put_chip(r,g_clock,x-8,h,12+i*2+j*3,6)
               call put_chip(r,g_and,x-3,h)
               call connect(r,o+1,o+2)
               if(id==3)then
                  call connect(r,1,o+2,2,2)
               else
                  call put_chip(r,g_key,x-8,h+3,initial=1)
                  call connect(r,r%n,o+2,2,3)
               endif
               call put_chip(r,g_count,x+2,h);k=r%n
               call connect(r,o+2,k)
               call put_chip(r,g_digit,x+10,h)
               do t=1,4
                  call connect(r,k,k+1,t,t,t)
                  call put_chip(r,g_lamp,x+6,h-3+t)
                  call connect(r,k,r%n,1,t,t)
               enddo
               if(id==4.and.o>0)then
                  call put_chip(r,g_rgb,x+12,h+2)
                  call connect(r,1,r%n,1,4)
                  call connect(r,k,r%n,2,2,2)
               endif
            enddo
         enddo
         return
      end select
      if(fault(b)/='')return
      call install_layout(b);call begin_tape
      pressed=.false.;d=2;k=1
      do t=1,len(keys)
         if(id==1)then
            if(ground==1)d=2-2*mod((cell_of(py)+9)/8,2)
            m=d
            do j=1,8
               if(pressed(j))cycle
               if(within_reach(r%c(j*3-2)))then
                  m=m+8;pressed(j)=.true.;exit
               endif
            enddo
         else
            m=2
            if(k<=24.and.px>=(-84+k*6)*tile)then
               if(ground==1.and.cell_of(py)==14-3*k)then
                  k=k+1
               else
                  m=6
               endif
            endif
         endif
         keys(t:t)=alphabet(m+1:m+1)
         call advance(m,e)
         if(won/=0.or.dead/=0)exit
      enddo
      if(won==0)return
      p%computer%keys=keys(:t)
      if(.not.check_route(b,p%computer))p%computer=input_run()
    end associate
  end subroutine
