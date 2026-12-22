! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! Front-panel registers. A profile remembers its own custom card even
! while another tube is selected. Nothing here belongs to a creation.
module monitors
  implicit none
  integer,parameter :: dial_count=24,custom_slot=11
  character(24),parameter :: monitor_name(11)=[character(24)::'CLASSIC','SOFT BLOOM','COLOUR CRT',&
    'GREEN PHOSPHOR','AMBER PHOSPHOR','VINTAGE MONOCHROME LCD','EARLY COLOUR LCD',&
    'PLASMA DISPLAY','VACUUM FLUORESCENT VFD','MODERN LCD','CUSTOM']
  character(15),parameter :: pigments(9)=[character(15)::'ORIGINAL','COLOUR CRT','GREEN','AMBER',&
    'OLIVE LCD','COLOUR LCD','PLASMA','CYAN VFD','DIGITAL']
  character(16),parameter :: dials(24)=[character(16)::&
    'COLOUR SYSTEM','BRIGHTNESS','BLACK LEVEL','GAMMA','WARMTH','GRAIN',&
    'BLOOM','THRESHOLD','GLOW RADIUS','COLOUR BLEED','RGB OFFSET','SOFTNESS',&
    'SCANLINES','LINE SPACING','BEAM WIDTH','RGB MASK','CELL GRID','EDGE SHADE',&
    'AFTERGLOW','LCD DARKEN','LCD LIGHTEN','CURVATURE','ROUND CORNERS','DETAIL']
  character(51),parameter :: tips(24)=[character(51)::&
    'Choose the screen material and palette.', 'Adjust the overall light output.',&
    'Lift dark detail out of black.', 'Raise or lower the middle tones.',&
    'Balance cool blue and warm red.', 'Add faint moving specks. Zero turns them off.',&
    'Let bright coloured lamps light their surrounds.', 'Raise to limit glow to the brightest lights.',&
    'Control how far light spills from each source.', 'Spread colour along each row.',&
    'Shift red and blue edges in opposite directions.', 'Blend adjacent dots or sharpen their edges.',&
    'Set the depth of the dark gaps between lines.', 'Set the gap between beam sweeps.',&
    'Widen each trace to narrow the dark bands.', 'Reveal red, green and blue phosphor stripes.',&
    'Reveal the gaps between neighbouring cells.', 'Shade the edges like curved glass or a backlight.',&
    'Slow the fading of bright phosphor trails.', 'Time for a cell to move towards a darker shade.',&
    'Time for a cell to return to a lighter shade.', 'Bend the glass. The pointer follows the image.',&
    'Soften the corners of the glass surround.', 'Economy limits the output raster to 720p.']
  integer,parameter :: dial_min(24)=[1,0,0,0,0,0, 0,0,1,0,0,0, 0,1,0,0,0,0, 0,0,0,0,0,1]
  integer,parameter :: dial_max(24)=[9,10,10,10,10,10,10,10,10,10,10,10,10,5,10,10,10,10,10,10,10,10,10,2]
  integer,parameter :: cards(24,10)=reshape([&
  ! tint/light/floor/gamma/heat/grain | spill/cut/range/bleed/rgb/soft
  ! lines/pitch/beam/mask/cell/shade | persistence/dark/light/bend/round/detail
     1,5,0,5,5,0, 0,5,5,0,0,2, 0,1,5,0,0,0, 0,0,0,0,0,2,&
     1,5,0,5,5,0, 6,5,5,0,0,2, 0,1,5,0,0,1, 0,0,0,0,0,2,&
     2,7,0,5,5,0, 6,4,4,2,1,3, 6,1,4,4,0,4, 2,0,0,3,3,2,&
     3,6,0,5,5,0, 7,4,5,0,0,3, 4,1,5,0,0,5, 5,0,0,1,3,2,&
     4,6,0,5,5,0, 7,4,6,0,0,3, 4,1,5,0,0,5, 5,0,0,1,3,2,&
     5,5,0,5,5,0, 0,5,4,0,0,2, 0,1,5,0,7,4, 0,3,5,0,0,2,&
     6,5,0,5,5,0, 0,5,4,0,0,2, 0,1,5,2,4,3, 0,2,3,0,0,2,&
     7,6,0,5,5,0, 5,4,3,0,0,2, 0,1,5,0,9,2, 1,0,0,0,1,2,&
     8,6,0,5,5,0, 7,3,4,0,0,3, 1,1,6,0,4,4, 2,0,0,0,2,2,&
     9,5,0,5,5,0, 0,5,4,0,0,2, 0,1,5,3,2,0, 0,0,0,0,0,2],[24,10])
  type monitor_card
     integer :: slot=1, own(24)=cards(:,3)
  end type
  type monitor_bank
     type(monitor_card) :: area(4)
     logical :: linked=.true.
  end type
  type(monitor_bank),save :: screens,fx_trial
  logical :: lab_open=.false.,lab_pattern=.false.,lab_compare=.false.,lab_drag=.false.
  integer :: lab_area=2,lab_page=1,lab_row=0,lab_split=0,fx_origin(4)=3
  integer :: visual_epoch=0
  integer,parameter :: lab_x=12,lab_y=63,lab_w=260,lab_h=147
  integer,parameter :: card_bytes=4+4*25
contains
  function knobs(m) result(k)
    type(monitor_card),intent(in)::m
    integer k(24)
    k=m%own
    if(m%slot/=custom_slot)k=cards(:,m%slot)
  end function
  function pack_screens(bank) result(s)
    type(monitor_bank),intent(in)::bank
    character(card_bytes) s
    integer i,j,b
    s='PH1'//merge('L','S',bank%linked)
    do i=1,4
       b=5+(i-1)*25
       s(b:b)=achar(65+bank%area(i)%slot)
       do j=1,24
          s(b+j:b+j)=achar(65+bank%area(i)%own(j))
       enddo
    enddo
  end function
  logical function unpack_screens(s,bank) result(valid)
    character(*),intent(in)::s
    type(monitor_bank),intent(out)::bank
    type(monitor_bank) a
    integer i,j,b
    a=monitor_bank()
    valid=.false.;bank=monitor_bank()
    if(len(s)/=card_bytes)return
    if(s(:3)/='PH1'.or.index('LS',s(4:4))==0)return
    a%linked=s(4:4)=='L'
    do i=1,4
       b=5+(i-1)*25
       a%area(i)%slot=iachar(s(b:b))-65
       if(a%area(i)%slot<1.or.a%area(i)%slot>11)return
       do j=1,24
          a%area(i)%own(j)=iachar(s(b+j:b+j))-65
       enddo
       if(any(a%area(i)%own<dial_min).or.any(a%area(i)%own>dial_max))return
       if(a%linked.and.s(b:b+24)/=s(5:29))return
    enddo
    valid=.true.;bank=a
  end function
  subroutine cut_video
    visual_epoch=mod(visual_epoch,1000000)+1
  end subroutine
  subroutine enter_lab(area)
    integer area
    fx_trial=screens;lab_area=area;lab_page=1;lab_row=0;lab_split=0
    lab_open=.true.;lab_pattern=.false.;lab_compare=.false.;lab_drag=.false.
    fx_origin=fx_trial%area%slot
    where(fx_origin==custom_slot)fx_origin=3
    call cut_video
  end subroutine
  subroutine tune_dial(id)
    integer id,i,k(24),delta,v
    associate(m=>fx_trial%area(lab_area))
      select case(id)
      case(2000)
         fx_trial%linked=.not.fx_trial%linked
      case(2001:2004)
         lab_area=id-2000
      case(2005,2006)
         m%slot=1+modulo(m%slot-1+merge(1,-1,id==2006),11)
         lab_row=0
      case(2007,2008)
         lab_page=1+modulo(lab_page-1+merge(1,-1,id==2008),4)
         lab_row=1
      case(2009)
         lab_pattern=.not.lab_pattern;call cut_video
      case(2010)
         lab_compare=.not.lab_compare
      case(2011)
         lab_split=merge(50,0,lab_split==0)
      case(2012)
         m%slot=fx_origin(lab_area)
         m%own=cards(:,m%slot)
      case(2013)
         fx_trial=monitor_bank();fx_origin=1;lab_split=0;lab_compare=.false.
      case(2021:2026,2031:2036)
         lab_row=mod(id,10);i=6*(lab_page-1)+lab_row
         k=knobs(m);delta=merge(1,-1,id>=2031)
         v=max(dial_min(i),min(dial_max(i),k(i)+delta))
         if(v/=k(i))then
            k(i)=v;m%own=k;m%slot=custom_slot
         endif
      end select
    end associate
    if(fx_trial%linked)then
       do i=1,4
          if(i/=lab_area)fx_trial%area(i)=fx_trial%area(lab_area)
       enddo
    endif
    i=fx_trial%area(lab_area)%slot
    if(i/=custom_slot)fx_origin(lab_area)=i
    if(fx_trial%linked)fx_origin=fx_origin(lab_area)
  end subroutine
end module
