
-- =============================================
-- Author:  
-- Create date: 2015.10.12
-- Description:	사원출근교육_엑셀데이터검증

-- exec P_엑셀데이터검증_사원출근교육 '202002','0000000016'
-- select * from 엑셀데이터검증
-- =============================================
CREATE PROCEDURE [dbo].[P_엑셀데이터검증_사원출근교육](
	  @작업일자   varchar(10) = ''
	, @점포코드   varchar(10) = '' 
)
AS
BEGIN
	SET NOCOUNT ON;
	  
	declare 
		@n작업일자 varchar(10)

	select @n작업일자 = convert(varchar(8), dateadd(dd, -1, dateadd(mm, 1, left(@작업일자, 6) + '01')), 112)

	-- select convert(varchar(8),dateadd(dd,-1,dateadd(mm,1,'201509'+'01')),112)
	
	select case when left(a.검증항목1, 6) = LEFT(a.입력항목1, 6) then '정상' else '오류' end as 영업일확인
		   , case when isnull(b.사원코드, '') = '' then '오류' else '정상' end as 사원코드확인
		   , case when X.CNT > 1 and isnull(b.사원코드, '') <> '' then '오류' else '정상' end as 사원중복확인
		   , a.입력항목1 as 영업일
		   , case when isnull(b.사원코드, '') = '' then a.입력항목2 else b.사원코드 end as 사원코드
		   , case when isnull(b.사원코드, '') = '' then a.입력항목3 else b.사원명 end as 사원명
		   --, b.사원명
		   , a.입력항목4 as 출근여부, a.입력항목5 as 교육참석, a.입력항목6 as 비고
		   , b.소속조직명 as 조직정보
	 from 엑셀데이터검증 as a (nolock)
		   left outer join 
		   사원마스터v as b (nolock)
		   on a.입력항목2 = b.사원코드
		   left outer join
		   (select COUNT(*) as CNT, 입력항목1, 입력항목2
		      from 엑셀데이터검증 (nolock)
		     where 프로그램명 = 'SawonWorkDayMng'
		       and 작업일자 = @n작업일자
		     group by 입력항목1, 입력항목2
		   ) as X
		   on a.입력항목2 = X.입력항목2 and a.입력항목1 = X.입력항목1
	 where 프로그램명 = 'SawonWorkDayMng'
	   and a.작업일자 = @n작업일자
	   /*and b.본부코드 like @본부코드 + '%'
	   and b.지사코드 like @지사코드 + '%'
	   and b.지점코드 like @지점코드 + '%'
	   and b.팀코드 like @팀코드 + '%'*/
	 order by a.입력항목2, a.입력항목1

END