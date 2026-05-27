/*
  -- 지사 수수료 업로드 현황조회.
  -- 완료여부 수정가능하게
  -- IC,KIM  2016.10.31
  -- 2016.12.28 S.H.J 테이블, 컬럼 변경
*/
 --  P_CloseMasterPgm_p0_PayUploading_현황 'd',N'201609',N'ISR104',NULL,N'ADMIN'
 -- delete select * from SY_마감관리_지사수수료_정산마감

CREATE proc [dbo].[P_CloseMasterPgm_p0_PayUploading_현황]
@구분				 varchar(1)='s',
@업적년월			 varchar(6)='',
@보험사코드			 varchar(10)='',
@건별마감			 VARCHAR(1)='',		--A/B/C/D
@건별마감_비고		 VARCHAR(500)='',
@수수료정산			 VARCHAR(1)='',		 -- T/F
@수수료정산_지사오픈 VARCHAR(1)='',	    -- T/F
@등록사원코드		 varchar(10)='',
@비고				 varchar(500) =''
as
  set nocount on;

  DECLARE @지급년월 VARCHAR(6) = '';
  SET @지급년월 = CONVERT(VARCHAR(6),DATEADD(MM,1,@업적년월+'01'),112);

if @구분 = 's' begin  -- 보험사별 마감조회

  if not exists(select 'x' from SY_마감관리_지사수수료_정산마감 where 업적년월 = @업적년월 AND 마감구분 = '수입') 
  begin
     insert into SY_마감관리_지사수수료_정산마감(업적년월,지급년월,보험사코드,마감구분,건별마감,수수료정산,수수료정산_지사오픈,등록사원코드,등록일자,수정사원코드,수정일자)
	 select @업적년월, @지급년월,cd_code,'수입','A','F','F',@등록사원코드,GETDATE() ,@등록사원코드,GETDATE() from SY_HRCODE where CL_CODE ='IS01' and cd_code <> '*' and yn_use ='T'
  end
    select 업적년월,보험사코드,b.NM_CODE 보험사명,건별마감, 건별마감_비고,수수료정산,수수료정산_지사오픈,a.등록사원코드,c.사원명 , a.등록일자
	  from SY_마감관리_지사수수료_정산마감 a
	  inner join SY_HRCODE b on a.보험사코드 = b.CD_CODE and b.CL_CODE='IS01'
	  left outer join 사원마스터 c on a.등록사원코드 = c.사원코드 
	 where 업적년월 = @업적년월 
	  AND 마감구분 = '수입'
end

if @구분 = 'u' begin  -- 수정
  
   update a 
      set 건별마감				= @건별마감,
		  건별마감_비고			= @건별마감_비고,
		  수수료정산			= @수수료정산,
		  수수료정산_지사오픈	= @수수료정산_지사오픈,
		  수정사원코드			= @등록사원코드 ,
		  수정일자				= GETDATE()
	 from SY_마감관리_지사수수료_정산마감 a
    where 업적년월 = @업적년월
	  and 보험사코드 = @보험사코드 
	  AND 마감구분 = '수입'      
end


if @구분 = 'd' begin  -- 상세이력조회 
 
 select 업적년월,보험사코드,b.NM_CODE 보험사명,정산항목,업로드횟수,
       case when a.정산완료여부='F' then '0' else '1' end 정산완료여부,
	   작업일자,
	   (select 사원명 from 사원마스터 where 사원코드 = a.등록사원코드 ) 작업자
 from RAW_보험사별_업로드_정산항목_이력 a
   inner join SY_HRCODE b on a.보험사코드 = b.CD_CODE and b.CL_CODE='IS01'
 where a.업적년월 = @업적년월 
   and a.보험사코드 like @보험사코드 +'%'

end
 

/*
   create table SY_마감관리_지사수수료_정산마감(
    업적년월       nvarchar(6) not null,
	보험사코드     nvarchar(10) not null,
	마감여부       nvarchar(1) null default '0',
	등록사원코드   nvarchar(10) not null default 'ADMIN',
	등록일자       datetime not null default getdate(),
    primary key(업적년월,보험사코드)
   )
*/
 
