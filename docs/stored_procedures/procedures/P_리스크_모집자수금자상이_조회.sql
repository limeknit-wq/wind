
-- =============================================
-- Author:		박지영
-- Create date: 2020.03.20
-- Description:	모집자수금자상이

-- select * from 계약마스터_통계V
-- exec [dbo].[P_리스크_모집자수금자상이_조회] '0000000000', '202011', '', '', '', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_모집자수금자상이_조회]
(
  @점포코드		varchar(10) = ''
 , @기준년월	varchar(8) = ''
 , @사원코드	varchar(8) = ''
 , @인사유의자	varchar(10) = ''
 , @증권번호	varchar(50) = ''
 , @보험사코드	varchar(10) = ''
)
as
begin

	set nocount on;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	if @보험사코드 = 'ISR100' set @보험사코드 = 'ISR1'
	else if @보험사코드 = 'ISR200' set @보험사코드 = 'ISR2'

	select  a2.사업단명 as 사업단명
			, a2.본부명 as 본부명
			, a2.지점명 as 지점명
			, a2.센터명 
			, a2.팀명 
			, a2.사원코드
			, a2.사원명 as 사원명
			, a2.직급명_new as 직급
			, a.보험사코드 as 보험사
			, a.증권번호
			, a.보종
			, a.보험료
			, a.회차
			, a.계약자
			, a.계약일자
			--, a.계약상태    
			, hr.NM_CODE as 계약상태
			, a.상품명 as 상품명
			, a.모집사원코드 as 모집인코드
			, a3.사원명 as 모집인
			, a3.재직구분명 as 재직구분
			, a.수금사원코드 as 수금인코드
			, a2.사원명 as 수금인
			, 0 CHK
	from 리스크_모집자수금자상이 a(nolock)
	inner join 사원마스터v a2(nolock) on a2.사원코드 = a.관련사원코드  	
	inner join F_ORG_TopDown(@점포코드) b on	a2.직상점포코드 = b.점포코드 
	left outer join 사원마스터v a3(nolock) on a3.사원코드 = a.모집사원코드 
	left outer join SY_HRCODE hr(nolock) on a.계약상태 = hr.CD_CODE and hr.CL_CODE = 'IS139'
	where a.기준년월 = @기준년월
	and a.관련사원코드 like '%'+@사원코드+'%'
	and a.보험사코드 like @보험사코드+'%'
	and a.증권번호 like '%'+@증권번호+'%'

	order by b.순서3
	   
/*
	  -- 납입회차기준...

	 select convert(varchar(8), dateadd(m,-12,'202009'+'01'),112) 
	 20190901

	 select convert(varchar(8), dateadd(d,-1,'202009'+'01'),112) 
	 20200831

	 수금자 기준 13회차 이내 보유계약 중 이라는 조건을 만족하는지 확인
	  
[모집자수금자상이] :
	 202009 기준 조회시 => 20190901 부터 20200831  이렇게 조회하고 있음
	  => 맞는지 확인해주세요
	  */



	SET TRANSACTION ISOLATION LEVEL READ COMMITTED

end