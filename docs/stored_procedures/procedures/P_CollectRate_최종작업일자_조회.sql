-- =============================================
-- Author:		오종민
-- Create date: 2016.07.11
-- Description:	수금율 최종작업일자 조회

-- exec P_CollectRate_최종작업일자_조회 '사원별', '201701'
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectRate_최종작업일자_조회](
	@조회구분	varchar(20) = '사원별'
	, @업적년월	varchar(6)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @조회구분 = '사원별'
	begin
		select	a.보험사코드, b.NM_CODE as 보험사명 
				, '(' + max(convert(varchar(22), dateadd(d, 0, 수정일자), 120)) + ' 현재)' as 최종작업일자
		from	계약_수금마스터 (nolock) a
		  inner join SY_HRCODE b(nolock) on b.CL_CODE = 'IS01' and b.CD_CODE = a.보험사코드 
		where	업적년월 = @업적년월
		group by a.보험사코드,b.NM_CODE
	end

	if @조회구분 = '증권별'
	begin
		select	max(convert(varchar(22), dateadd(d, 0, 수정일자), 120)) + ' 현재' as 최종작업일자
		from	계약_수금마스터 (nolock)
		where	업적년월 = @업적년월
	end
END

