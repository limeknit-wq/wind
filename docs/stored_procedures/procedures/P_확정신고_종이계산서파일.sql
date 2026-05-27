 
/*
-- drop table 확정신고_종이계산서파일
create table 확정신고_종이계산서파일(
 일련번호     bigint not null identity(1,1),
 확정년월     varchar(6) not null,
 점포코드     varchar(10) not null,
 파일명       varchar(100) null,
 파일경로     varchar(300) null,
 비고         varchar(300) null,

 등록사원코드  varchar(10) null,
 등록일자      datetime default getdate(),
 수정사원코드  varchar(10) null,
 수정일자      datetime default getdate(),
 primary key(일련번호)
)
*/

 -- select *   from 확정신고_종이계산서파일

CREATE proc [dbo].[P_확정신고_종이계산서파일]
@구분            varchar(1) = 's',
@확정년월        varchar(6) = '',
@점포코드        varchar(10) = '',
@일련번호        bigint = 0,
@파일명          varchar(100) = '',
@파일경로        varchar(300) = '',
@비고            varchar(300) = '',
@등록사원코드    varchar(10) = ''
as
  set nocount on;

  set @점포코드 = isnull(@점포코드,'')
  if @점포코드 ='0000000000' 
     set @점포코드 = ''

  if @구분 = 's' begin

     select a.*,b.점포명 from 확정신고_종이계산서파일 a(nolock)
	  left outer join 점포마스터 b(nolock) on a.점포코드 = b.점포코드
	  where 확정년월 = @확정년월 
	    and a.점포코드 like @점포코드 +'%'

  end

  if @구분 = 'i' and exists( select 'x' from 확정신고_종이계산서파일 where 일련번호 = @일련번호 )
    set @구분 = 'u'

  if @구분 = 'i' begin

     insert into 확정신고_종이계산서파일(확정년월, 점포코드, 파일명, 파일경로, 비고, 등록사원코드, 수정사원코드)
	 select @확정년월, @점포코드, @파일명, @파일경로, @비고, @등록사원코드, @등록사원코드 

  end

  if @구분 = 'u' begin

      update a 
	   set 파일명       = @파일명, 
	       파일경로     = @파일경로,
		   비고         = @비고,
		   수정사원코드 = @등록사원코드,
		   수정일자     = getdate()
	  from 확정신고_종이계산서파일 a
	  where 일련번호 = @일련번호 

  end

  -- 사진만 삭제시
  if @구분 = 'p' begin
     update a
      set  파일명       = '', 
	       파일경로     = '',
		   --비고         = @비고,
		   수정사원코드 = @등록사원코드,
		   수정일자     = getdate()
	  from 확정신고_종이계산서파일 a
	  where 일련번호 = @일련번호 
  end

  if @구분 = 'd' begin
     delete 확정신고_종이계산서파일 where 일련번호 = @일련번호 
  end