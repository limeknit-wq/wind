
-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		오종민
-- Create date: 2016.01.25
-- Description:	지급명세표 상세조회

-- exec P_지급명세표_메가솔로몬_상세조회 '20200131', 'M050001', '과표'
-- exec P_지급명세표_메가솔로몬_상세조회 '20200131', 'M050001', '기지급공제'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급명세표_메가솔로몬_상세조회](
	 @지급일자 varchar(8)=''
	,@사원코드 varchar(15)=''
	,@수수료명 varchar(30)=''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
	       @업적년월       VARCHAR(6) = ''
	      ,@업적년월말일자 VARCHAR(8) = ''

	SET @업적년월     = LEFT(@지급일자,6);
	SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,1,@업적년월+'01')),112);

	--마감일자 (6자리: 마감년월) 화면에서 전달함으로... 마감년월 말일자로 설정
	SET @지급일자 = @업적년월말일자;

	if @수수료명 = '과표'
	begin
		select	(case when 해당사원직접반영 = 'Y' then 수금사원명 else 지사장명 end) as 사원명
				, 지사명, 지점명, 증권번호, 보험사명
				, 지급_공제항목, 비고, 지급액 - abs(공제액) as 지급액
		from	Pay_수수료_예외처리2V (NOLOCK)
		where	업적년월 = @업적년월
		and		수금사원 = @사원코드
		and		과표여부 = 'Y'
		and		원천세공제여부 = 'N'
		and		(isnull(지급액, 0) <> 0 or isnull(공제액, 0) <> 0)
	end -- end of if

	if @수수료명 = '비과표'
	begin
		select	(case when 해당사원직접반영 = 'Y' then 수금사원명 else 지사장명 end) as 사원명
				, 지사명, 지점명, 증권번호, 보험사명
				, 지급_공제항목, 비고, 지급액 - abs(공제액) as 지급액
		from	Pay_수수료_예외처리2V (NOLOCK)
		where	업적년월 = @업적년월
		and		수금사원 = @사원코드
		and		과표여부 = 'N'
		and		원천세공제여부 = 'N'
		and		(isnull(지급액, 0) <> 0 or isnull(공제액, 0) <> 0)
	end -- end of if

	if @수수료명 = '원천세기공제'
	begin
		select	(case when 해당사원직접반영 = 'Y' then 수금사원명 else 지사장명 end) as 사원명
				, 지사명, 지점명, 증권번호, 보험사명, 지급_공제항목 as 지급공제항목, 비고
				--, FLOOR((isnull(지급액, 0)-isnull(공제액, 0)) * 1.0 * 3 / 1000) * 10 + FLOOR((isnull(지급액, 0) - isnull(공제액, 0)) * 1.0 * 3 / 10000) * 10 as 공제세액
				,ISNULL(ROUND(((ISNULL(지급액,0) - ISNULL(공제액,0)) * 1.0 * 3/1000) * 10,-1,1) + ROUND(((ISNULL(지급액,0) - ISNULL(공제액,0)) * 1.0 * 3/10000) * 10,-1,1),0) as 공제세액  
		from	Pay_수수료_예외처리2V (NOLOCK)
		where	업적년월 = @업적년월
		and		수금사원 = @사원코드
		and		과표여부 = 'Y'
		and		원천세공제여부 = 'Y'
	end -- end of if
		 
	if @수수료명 = '기지급공제'
	begin
		select	(case when 해당사원직접반영 = 'Y' then 수금사원명 else 지사장명 end) as 사원명
				, 지사명, 지점명, 증권번호, 보험사명
				, 지급_공제항목, 비고, 지급액 - abs(공제액) as 지급액
		from	Pay_수수료_예외처리2V (NOLOCK)
		where	업적년월 = @업적년월
		and		수금사원 =  @사원코드
		and		원천세공제여부 = 'Y'
		and		과표여부 = 'Y'
		and		(isnull(지급액, 0) <> 0 or isnull(공제액, 0) <> 0)
	end -- end of if
END
