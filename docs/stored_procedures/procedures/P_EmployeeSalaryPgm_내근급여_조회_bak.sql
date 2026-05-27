-- =============================================
-- Author:		오종민
-- Create date: 2017.11.30
-- Description:	내근 급여 조회

-- exec P_EmployeeSalaryPgm_내근급여_조회 's', '201711', '201711', '', '0000000001'
-- exec P_EmployeeSalaryPgm_내근급여_조회 'd', '201711', '', '150410002'
-- =============================================
Create PROCEDURE [dbo].[P_EmployeeSalaryPgm_내근급여_조회_bak](
	@조회구분		varchar(2)	= 's'
	, @지급시작년월	varchar(6)	= ''
	, @지급종료년월	varchar(6)	= ''
	, @사원코드		varchar(10)	= ''
	, @점포코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @조회구분 = 's'
	begin
		select @사원코드 = isnull(@사원코드, '')

		select	a.본부명, a.지사명, a.지점명, 지급년월, 사원코드, 사원명
				, 차인지급액, 급여계, 기본급, 중식대, 자가운전, 육아수당, 모집수당, 기타지급1, 기타지급2, 기타지급3
				, 공제계, 국민연금, 건강보험, 노인장기요양, 고용보험, 갑근세, 주민세, 연말정산환급금, 기타공제1, 기타공제2
		from	사원_내근급여명세서v as a (nolock)
				inner join F_ORG_TopDown(@점포코드) as b
				on a.직상점포코드 = b.점포코드
		where	지급년월 between @지급시작년월 and @지급종료년월
		and		case when @사원코드 = '' then '1' else 사원코드 end
		=		case when @사원코드 = '' then '1' else @사원코드 end
	end -- end of if @조회구분 : s
	
	if @조회구분 = 'd'
	begin
		select	left(a.지급년월,4) + '년 ' + right(a.지급년월,2) + '월 급여명세서' as 제목
                , '한국보험금융(주)' as 회사명
                ,a.본부명, a.지사명, a.지점명, a.팀명, 지급년월, 사원코드, 사원명, 직책
				, 차인지급액, 급여계, 기본급, 중식대, 자가운전, 육아수당, 모집수당, 기타지급1, 기타지급2, 기타지급3
				, 공제계, 국민연금, 건강보험, 노인장기요양, 고용보험, 갑근세, 주민세, 연말정산환급금, 기타공제1, 기타공제2
		from	사원_내근급여명세서v as a (nolock)
		where	지급년월	= @지급시작년월
		and		사원코드	= @사원코드
	end -- end of if @조회구분 : d
END
