-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:김종진
-- Create date: 2015.05.26
-- Description:	메가-미래라이프 : 성과수수료

-- select dbo.f_성과수수료_미래라이프('0000000008','20230927',10000,'생보','','보장','성과수수료',1,'')
-- =============================================
CREATE FUNCTION [dbo].[f_성과수수료_미래라이프]
(
	 @본부코드	  varchar(10)
	,@계약일자	  varchar(8)
	,@정산월초	  float
	,@보험사구분  varchar(10)
	,@계약구분	  varchar(10)
	,@상품종류	  varchar(10)
	,@수수료명	  varchar(50)
	,@근속년수	  int
	,@율구분	  varchar(10)
)
RETURNS float
AS
BEGIN
	DECLARE 
		 @RtnVal	float = 0
		,@수수료율	float = 0

	
	if @수수료명 = '성과수수료'
	begin
		select	@수수료율 = 수수료율
		from	dbo.성과수수료규정 (nolock)
		where	@계약일자 between 시작일자 and 종료일자
		and		isnull(보험사구분,'') = @보험사구분
		and		isnull(상품구분,'') = @상품종류
		and		isnull(수수료명,'') = @수수료명
        and		isnull(본부,'') = @본부코드 -- 2023-10-12 추가
		and		SEQ = (	select	max(SEQ)
						from	dbo.성과수수료규정 (nolock)
						where	@계약일자 between 시작일자 and 종료일자
						and		isnull(보험사구분,'') = @보험사구분
						and		isnull(상품구분,'') = @상품종류
						and		isnull(수수료명,'') = @수수료명
                        and		isnull(본부,'') = @본부코드) -- 2023-10-12 추가

	end -- end of if : 성과수수료

	if @수수료명 = '장기근속수수료'
	begin
		select	@수수료율 = 수수료율
		from	dbo.성과수수료규정 (nolock)
		where	@계약일자 between 시작일자 and 종료일자
		and		isnull(보험사구분,'') = @보험사구분
		and		isnull(상품구분,'') = @상품종류
		and		isnull(수수료명,'') = @수수료명
        and		isnull(본부,'') = @본부코드  -- 2023-10-12 추가
		and		@근속년수 between 시작구간 and 종료구간
		and		SEQ = (select	max(SEQ)
						from	dbo.성과수수료규정 (nolock)
						where	@계약일자 between 시작일자 and 종료일자
						and		isnull(보험사구분,'') = @보험사구분
						and		isnull(상품구분,'') = @상품종류
						and		isnull(수수료명,'') = @수수료명
                        and		isnull(본부,'') = @본부코드  -- 2023-10-12 추가
						and		@근속년수 between 시작구간 and 종료구간)

	end --end of if : 장기근속수수료



	if @율구분 = '금액'
		select @RtnVal = @수수료율
	else
		select @RtnVal = @정산월초 * (@수수료율/100.0)


	RETURN @RtnVal

END
