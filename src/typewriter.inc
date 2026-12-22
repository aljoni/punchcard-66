! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
  subroutine open_type(kind)
    integer kind
    character(18),parameter :: titles(*)=[character(18)::'TITLE','CREATOR','DESCRIPTION','TAGS']
    character(18),parameter :: paper_names(30:35)=[character(18)::'NUMBER OF CARDS','TAPE LENGTH','GO TO COLUMN',&
         'DRIVE OR LENGTH','MOVE TO POSITION','GO TO CARD']
    typing_pad=.true.;field_kind=kind;letter=1;line_in='';type_note='';clear_armed=.false.;lower=.false.
    select case(kind)
    case(1)
       field_name=titles(edit_field);letter_limit=48
       select case(edit_field)
       case(1)
          line_in=form%name
       case(2)
          line_in=form%author
       case(3)
          line_in=form%note;letter_limit=120
       case(4)
          line_in=form%tags
       end select
    case(2)
       line_in=paper_text;field_name='LABEL';letter_limit=merge(16,24,paper_field==op_name)
       if(paper_field>=30)then
          field_name=paper_names(paper_field);letter_limit=7
       endif
    case(3)
       field_name='ADDRESS MAP';line_in=entry;letter_limit=len(entry)
       type_note=direction_note
    case(4)
       typed_exchange=.true.;letter_limit=64
       field_name='EXPORT '//trim(extension)
       if(dialog==1)field_name='IMPORT WITH EXTENSION'
       if(dialog==3)field_name='MIDI FILE WITH EXTENSION'
       type_note='SHARED FOLDER / DECKS / EXCHANGE'
    case(5)
       field_name='CARD DETAILS';line_in=details_message;details_message='';letter_limit=len(line_in)
    end select
    used=len_trim(line_in);insert_at=used
  end subroutine
  subroutine edit_letters(t)
    character(*) t
    if(field_kind==5.or..not.printable(t))return
    if(field_kind==2.and.paper_field>=30.and.verify(t,'0123456789')/=0)return
    if(used+len(t)>letter_limit)then
       type_note='FIELD FULL / REMOVE A CHARACTER';return
    endif
    line_in=line_in(:insert_at)//t//line_in(insert_at+1:used)
    used=used+len(t);insert_at=insert_at+len(t);clear_armed=.false.
  end subroutine
  subroutine type_done(ok)
    logical ok
    character(:),allocatable :: folder,name
    integer n
    select case(field_kind)
    case(1)
       if(ok)then
          fresh_text=.true.;call input_text(line_in(:used),.false.)
       endif
    case(2)
       if(ok)then
          paper_text='';paper_cursor=0;call paper_input(line_in(:used));call submit_paper
       else
          paper_field=0
       endif
    case(3)
       if(ok)then
          entry='';entry_end=0;call map_text(line_in(:used),.false.)
          if(entry_end/=used)then
             type_note='USE LETTERS, DIGITS, SPACE OR ,.-_ /';return
          endif
          call map_action(submit_key)
          if(map_typing)then
             type_note=direction_note;return
          endif
       else
          map_typing=.false.;map_field=0
       endif
    case(4)
       if(ok)then
          name=trim(line_in);n=len(name)
          type_note='USE A FILENAME WITHOUT PATH OR SPECIAL CHARACTERS'
          if(n==0.or.len(root)==0.or.files%blocked)return
          if(index(name,'..')/=0.or.name(1:1)=='.'.or.name(n:n)=='.')return
          if(verify(capitals(name),'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ._-')/=0)return
          if(dialog==1)then
             type_note='INCLUDE .P66BAY, .P66DECK, .P66RUN OR .P66PAPER'
             if(index(capitals(name),'.P66')==0)return
          endif
          folder=join(root,'exchange');type_note='CANNOT ACCESS DECKS / EXCHANGE'
          if(.not.make_dir(root))return
          if(.not.make_dir(folder))return
          if((dialog==1.or.dialog==3).and..not.exists(join(folder,name)))then
             type_note='NO SUCH FILE IN DECKS / EXCHANGE';return
          endif
          if(dialog==3)then
             call midi_file(join(folder,name))
          else if(paper_open)then
             call paper_file(join(folder,name))
          else
             call choose_path(join(folder,name))
          endif
       else
          dialog=0
       endif
       typed_exchange=.false.
    end select
    typing_pad=.false.;field_kind=0
  end subroutine
  subroutine type_key(k,pad)
    integer k,n
    logical pad
    character ch
    if(k/=76)clear_armed=.false.
    if(field_kind==5)then
       if(k==40.or.k==41.or.k==58)call type_done(.false.)
       if(k==81)letter=min(9,letter+1)
       if(k==82)letter=max(1,letter-1)
       return
    endif
    select case(k)
    case(41)
       call type_done(.false.)
    case(58,21)
       if(pad.or.k==58)call type_done(.true.)
    case(40)
       if(.not.pad)then ! Physical Return accepts the field.
          call type_done(.true.);return
       endif
       ch=key_rows(letter:letter)
       if(lower.and.ch>='A'.and.ch<='Z')ch=achar(ichar(ch)+32)
       call edit_letters(ch)
    case(44)
       if(pad)call edit_letters(' ')
    case(43)
       lower=.not.lower
    case(76)
       if(clear_armed)then
          line_in='';used=0;insert_at=0;clear_armed=.false.;type_note=''
       else
          clear_armed=.true.
       endif
    case(42,75)
       n=insert_at
       if(n==0)return
       do while(n>1)
          if(iand(ichar(line_in(n:n)),192)/=128)exit
          n=n-1
       enddo
       if(k==42)then
          line_in=line_in(:n-1)//line_in(insert_at+1:used);used=used-insert_at+n-1
       endif
       insert_at=n-1
    case(78)
       insert_at=min(used,insert_at+1)
       do while(insert_at<used)
          if(iand(ichar(line_in(insert_at+1:insert_at+1)),192)/=128)exit
          insert_at=insert_at+1
       enddo
    case(74)
       insert_at=0
    case(77)
       insert_at=used
    case(79,80)
       letter=1+10*((letter-1)/10)+modulo(letter-1+merge(1,-1,k==79),10)
    case(81,82)
       letter=1+modulo(letter-1+merge(10,-10,k==81),50)
    end select
  end subroutine
  subroutine draw_type()
    integer x,y,j,i,k,d,first
    character(1025) visible
    character ch
    call panel_box(13,9,486,270,steelc,deep,ink)
    call box(18,14,476,24,paper)
    call stamp(29,22,'06 / '//trim(field_name),1,ink)
    if(field_kind==5)then
       visible=shown(line_in)
       do j=1,13
          first=(j+letter-2)*72+1
          if(first>len(visible))exit
          call stamp(31,30+j*16,visible(first:min(first+71,len(visible))),1,milk)
       enddo
       call center(256,257,'UP / DOWN SCROLL     EAST RETURN',1,ice);return
    endif
    call stamp(404,22,num(used)//' / '//num(letter_limit),1,brown)
    call box(23,43,466,25,ink)
    visible=shown(line_in(:insert_at)//'|'//line_in(insert_at+1:used))
    d=insert_at+1
    do i=1,insert_at
       if(iand(ichar(line_in(i:i)),192)==128)d=d-1
    enddo
    first=max(1,d-70)
    call stamp(32,52,visible(first:first+73),1,mint)
    call box(32+6*(d-first),49,2,13,lemon)
    do j=1,50
       x=26+46*mod(j-1,10);y=74+27*((j-1)/10)
       ch=key_rows(j:j)
       k=merge(orange,merge(blue,slate,j<=10),j==letter)
       call soft(x,y+2,43,23,ink);call soft(x,y,43,23,k)
       call center(x+21,y+5,ch,2,merge(ink,milk,j==letter))
    enddo
    call stamp(26,216,merge('LOWER','UPPER',lower)//'  VIEW CASE    LB RB CURSOR    WEST DELETE    NORTH SPACE',1,peach)
    call stamp(26,232,'SOUTH TYPE    EAST CANCEL    MENU DONE    LT CLEAR TWICE',1,milk)
    if(clear_armed)then
       call center(256,254,'CLEAR THE FIELD? PRESS AGAIN TO CONFIRM.',1,orange)
    else
       call center(256,254,short(type_note,74),1,ice)
    endif
  end subroutine
