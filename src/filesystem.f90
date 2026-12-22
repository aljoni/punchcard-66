! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
! UTF-8 paths on every platform. SDL performs native file I/O and
! recursive directory creation. No paths are passed to a command shell.
module pc_files
  use iso_c_binding
  implicit none
  private
  public :: basedir,environment,saved_games,load_text,store_text,exists,empty_file,remove_file,make_dir,probe,join
  type,bind(c) :: path_info
    integer(c_int) category
    integer(c_int64_t) bytes,created,changed,accessed
  end type
  interface
    function base_path() bind(c,name="SDL_GetBasePath") result(p)
      import
      type(c_ptr) p
    end function
    function byte_count(p) bind(c,name="strlen") result(n)
      import
      type(c_ptr),value :: p
      integer(c_size_t) n
    end function
    logical(c_bool) function info(name,meta) bind(c,name="SDL_GetPathInfo")
      import
      character(c_char) name(*)
      type(path_info) meta
    end function
    logical(c_bool) function create_dir(name) bind(c,name="SDL_CreateDirectory")
      import
      character(c_char) name(*)
    end function
    logical(c_bool) function erase(name) bind(c,name="SDL_RemovePath")
      import
      character(c_char) name(*)
    end function
    function open_reader(name,mode) bind(c,name="SDL_IOFromFile") result(p)
      import
      character(c_char) name(*),mode(*)
      type(c_ptr) p
    end function
    integer(c_size_t) function read_bytes(p,bytes,n) bind(c,name="SDL_ReadIO")
      import
      type(c_ptr),value :: p
      character(c_char) bytes(*)
      integer(c_size_t),value :: n
    end function
    logical(c_bool) function close_reader(p) bind(c,name="SDL_CloseIO")
      import
      type(c_ptr),value :: p
    end function
    logical(c_bool) function put_bytes(name,bytes,n) bind(c,name="SDL_SaveFile")
      import
      character(c_char) name(*),bytes(*)
      integer(c_size_t),value :: n
    end function
#ifdef PUNCHCARD_WINDOWS
    integer(c_int) function known_folder(id,flags,token,out) bind(c,name="SHGetKnownFolderPath")
      import
      integer(c_int32_t) id(*)
      integer(c_int),value :: flags
      type(c_ptr),value :: token
      type(c_ptr) out
    end function
    subroutine task_free(p) bind(c,name="CoTaskMemFree")
      import
      type(c_ptr),value :: p
    end subroutine
    integer(c_int) function narrow(cp,flags,src,n,dest,cap,def,used) bind(c,name="WideCharToMultiByte")
      import
      integer(c_int),value :: cp,flags,n,cap
      type(c_ptr),value :: src,def,used
      character(c_char) dest(*)
    end function
    integer(c_int) function widen(cp,flags,src,n,dest,cap) bind(c,name="MultiByteToWideChar")
      import
      integer(c_int),value :: cp,flags,n,cap
      character(c_char) src(*)
      integer(c_int16_t) dest(*)
    end function
    integer(c_int) function get_env(key,out,n) bind(c,name="GetEnvironmentVariableW")
      import
      integer(c_int16_t) key(*),out(*)
      integer(c_int),value :: n
    end function
    integer(c_int) function move_file(src,dst,flags) bind(c,name="MoveFileExW")
      import
      integer(c_int16_t) src(*),dst(*)
      integer(c_int),value :: flags
    end function
    integer(c_int) function process_id() bind(c,name="GetCurrentProcessId")
      import
    end function
#else
    integer(c_int) function rename_file(src,dst) bind(c,name="rename")
      import
      character(c_char) src(*),dst(*)
    end function
#ifdef PUNCHCARD_LINUX
    integer(c_int) function publish(at1,src,at2,dst,flags) bind(c,name="renameat2")
      import
      integer(c_int),value :: at1,at2,flags
      character(c_char) src(*),dst(*)
    end function
#else
    integer(c_int) function publish(src,dst,flags) bind(c,name="renamex_np")
      import
      integer(c_int),value :: flags
      character(c_char) src(*),dst(*)
    end function
#endif
    integer(c_int) function process_id() bind(c,name="getpid")
      import
    end function
#endif
  end interface
contains
  function join(folder,name) result(full)
    character(*) folder,name
    character(:),allocatable :: full
    integer n
    n=len(folder)
    if(n==0) then
      full=''
    else if(folder(n:n)=='/'.or.folder(n:n)==achar(92)) then
      full=folder//name
    else
#ifdef PUNCHCARD_WINDOWS
      full=folder//achar(92)//name
#else
      full=folder//'/'//name
#endif
    endif
  end function

  function basedir() result(folder)
    character(:),allocatable :: folder
    type(c_ptr) p
    character(c_char),pointer :: buf(:)
    integer n,i
    folder=''
    p=base_path()
    if(.not.c_associated(p)) return
    n=int(byte_count(p))
    if(n<1) return
    call c_f_pointer(p,buf,[n])
    folder=repeat(' ',n)
    do i=1,n
      folder(i:i)=buf(i)
    enddo
#if !defined(PUNCHCARD_WINDOWS) && !defined(PUNCHCARD_LINUX)
    ! The plist requests the parent of the app. Handle a default SDL
    ! Resources path too, so a signed bundle is never a write target.
    i=index(folder,'.app/Contents/',back=.true.)
    if(i>0) folder=folder(:index(folder(:i),'/',back=.true.))
#endif
  end function

#ifdef PUNCHCARD_WINDOWS
  function utf8(p) result(value)
    type(c_ptr) p
    character(:),allocatable :: value
    character(1) dummy
    integer n
    n=narrow(65001,0,p,-1,dummy,0,c_null_ptr,c_null_ptr)
    allocate(character(max(0,n))::value)
    if(n<=0) return
    n=narrow(65001,0,p,-1,value,n,c_null_ptr,c_null_ptr)
    value=value(:max(0,n-1))
  end function
#endif
  function environment(key) result(value)
    character(*) key
    character(:),allocatable :: value
    integer n
#ifdef PUNCHCARD_WINDOWS
    integer(c_int16_t) name(64)
    integer(c_int16_t),allocatable,target :: buf(:)
    value=''
    if(widen(65001,0,key//c_null_char,-1,name,64)==0) return
    allocate(buf(32768))
    n=get_env(name,buf,size(buf))
    if(n>0.and.n<size(buf)) value=utf8(c_loc(buf))
#else
    call get_environment_variable(key,length=n)
    allocate(character(n)::value)
    if(n>0) call get_environment_variable(key,value)
#endif
  end function

  function saved_games() result(path)
    character(:),allocatable :: path
#ifdef PUNCHCARD_WINDOWS
    ! FOLDERID_SavedGames in the native little-endian GUID layout.
    integer(c_int32_t) :: id(4)=[int(z'4C5C32FF'),int(z'43B0BB9D'),int(z'722DB4B5'),int(z'A4AA4EE5')]
    type(c_ptr) p
    integer hr
    p=c_null_ptr
    ! KF_FLAG_DONT_VERIFY lets a missing directory be created by SDL.
    hr=known_folder(id,int(z'4000'),c_null_ptr,p)
    path=''
    if(hr==0.and.c_associated(p)) path=utf8(p)
    if(c_associated(p)) call task_free(p)
#else
    path=''
#endif
  end function

  logical function make_dir(dir)
    character(*) dir
    make_dir=.false.
    if(len(dir)>0) make_dir=create_dir(dir//c_null_char)
  end function
  logical function exists(file)
    character(*) file
    type(path_info) meta
    exists=info(file//c_null_char,meta)
  end function
  logical function empty_file(file)
    character(*) file
    type(path_info) meta
    empty_file=.false.
    if(info(file//c_null_char,meta)) empty_file=meta%category==1.and.meta%bytes==0
  end function
  subroutine remove_file(file)
    character(*) file
    logical ok
    ok=erase(file//c_null_char)
  end subroutine
  function load_text(file,limit) result(text)
    integer,optional :: limit
    integer cap,stat
    character(*) file
    character(:),allocatable :: text
    type(path_info) meta
    type(c_ptr) p
    integer(c_size_t) n
    character(:),allocatable :: buf
    text=''
    cap=4096
    if(present(limit)) cap=limit
    if(.not.info(file//c_null_char,meta)) return
    if(meta%category/=1.or.meta%bytes>cap.or.meta%bytes<1) return
    ! Bound even a file replaced or extended between the stat and the read.
    allocate(character(int(meta%bytes)+1)::buf,stat=stat)
    if(stat/=0) return
    p=open_reader(file//c_null_char,'rb'//c_null_char)
    if(.not.c_associated(p)) return
    n=read_bytes(p,buf,len(buf,kind=c_size_t))
    if(.not.close_reader(p)) return
    if(n==meta%bytes) text=buf(:int(n))
  end function
  function suffix() result(s)
    character(:),allocatable :: s
    character(48) t
    integer(c_int64_t) tick
    call system_clock(tick)
    write(t,'(a,i0,a,i0)') '.tmp-',process_id(),'-',tick
    s=trim(t)
  end function
  logical function probe(dir)
    character(*) dir
    character(:),allocatable :: name
    probe=make_dir(dir)
    if(.not.probe) return
    name=join(dir,'pc66'//suffix())
    probe=put_bytes(name//c_null_char,'1',1_c_size_t)
    if(probe) probe=erase(name//c_null_char)
  end function
  logical function store_text(file,text,replace)
    character(*) file,text
    logical replace
    character(:),allocatable :: tmp,check
#ifdef PUNCHCARD_WINDOWS
    integer(c_int16_t),allocatable :: w1(:),w2(:)
#endif
    store_text=.false.
    if(len(file)==0.or.len(text)==0) return
    tmp=file//suffix()
    if(exists(tmp)) return
    if(.not.put_bytes(tmp//c_null_char,text,len(text,kind=c_size_t))) goto 80
    check=load_text(tmp,len(text))
    if(len(check)/=len(text).or.check/=text) goto 80
#ifdef PUNCHCARD_WINDOWS
    allocate(w1(len(tmp)+1),w2(len(file)+1))
    if(widen(65001,0,tmp//c_null_char,-1,w1,size(w1))==0) goto 80
    if(widen(65001,0,file//c_null_char,-1,w2,size(w2))==0) goto 80
    store_text=move_file(w1,w2,merge(9,8,replace))/=0
#else
    if(replace) then
      store_text=rename_file(tmp//c_null_char,file//c_null_char)==0
    else
      ! Atomic no-clobber publication, including during legacy import.
#ifdef PUNCHCARD_LINUX
      store_text=publish(-100,tmp//c_null_char,-100,file//c_null_char,1)==0 ! AT_FDCWD, RENAME_NOREPLACE
#else
      store_text=publish(tmp//c_null_char,file//c_null_char,4)==0 ! RENAME_EXCL
#endif
    endif
#endif
80  if(exists(tmp)) call remove_file(tmp)
    if(.not.store_text) return
    check=load_text(file,len(text))
    store_text=len(check)==len(text).and.check==text
  end function
end module
