-- 신전산 MegaNet 반영 완료 
CREATE proc [dbo].[P_지급_환산규정](
	 @구분		varchar(1) = 'I' 
	,@SEQ		int	= 0
	,@본부		varchar(10) = ''
	,@지사		varchar(10) = ''
	,@지점		varchar(10) = ''
	,@보험사코드	varchar(20) = ''
	,@보험사구분	varchar(10) = ''
	,@상품구분	varchar(10) = ''
	,@납입시작	int = 0
	,@납입종료	int = 0
	,@납입주기	varchar(10) = ''
	,@상품코드	varchar(20) = ''
	,@상품명		varchar(100) = ''
	,@지급기준	varchar(10) = ''
	,@시작일자	varchar(8) = ''
	,@종료일자	varchar(8) = ''
	,@조정율		varchar(13) = ''
	,@조정율2	varchar(13) = ''
	,@조정율3	varchar(13) = ''
	,@종료구분	varchar(1) = 'N'
	,@등록자		varchar(15) = ''
 )
 as
 begin

	set nocount on

	declare
		 @n조정율	float
		,@n조정율2	float
		,@n조정율3	float
		,@nMsg		varchar(100)

	if @구분 = 'I'    
    begin
		begin TRY
			IF @조정율 = ''		SET @n조정율 = 0			ELSE  SET @n조정율	= CONVERT(float,@조정율)
			IF @조정율2 = ''		SET @n조정율2 = 0		ELSE  SET @n조정율2	= CONVERT(float,@조정율2)
			IF @조정율3 = ''		SET @n조정율3 = 0		ELSE  SET @n조정율3	= CONVERT(float,@조정율3)
		end TRY
		begin CATCH
		    SELECT @nMsg  = '조정율 등록에 실패 하였습니다.'
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		end CATCH

		SELECT @보험사구분 = CASE WHEN STR_RELATION2 = 'L' THEN '생보'
								  WHEN STR_RELATION2 = 'N' THEN '손보'
								  ELSE ''
							 END
		FROM	SY_HRCODE (NOLOCK)
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE = @보험사코드

	 update a 
	    set  본부		= @본부
			,지사		= @지사
			,지점		= @지점
			,보험사코드	= @보험사코드
			,보험사구분	= @보험사구분
			,상품구분	= @상품구분
			,납입시작	= @납입시작
			,납입종료	= @납입종료
			,납입주기	= @납입주기
			,상품코드	= @상품코드
			,상품명		= @상품명
			,지급기준	= @지급기준
			,시작일자	= @시작일자
			,종료일자	= @종료일자
			,조정율		= @조정율
			,조정율2		= @조정율2
			,조정율3		= @조정율3
			,종료구분	= @종료구분
			,등록자		= @등록자      
       from 지급_환산규정 a
      where SEQ = @SEQ
     
      if @@ROWCOUNT = 0 
	     insert into 지급_환산규정(본부,지사,지점,보험사코드,보험사구분,상품구분,납입시작,납입종료,납입주기,상품코드,상품명,지급기준
								  ,시작일자,종료일자,조정율,조정율2,조정율3,종료구분,등록자)
	     values(@본부,@지사,@지점,@보험사코드,@보험사구분,@상품구분,@납입시작,@납입종료,@납입주기,@상품코드,@상품명,@지급기준
				,@시작일자,@종료일자,@n조정율,@n조정율2,@n조정율3,@종료구분,@등록자)
    end -- end of if : I

	if @구분 = 'D'
		delete 	지급_환산규정 where SEQ = @SEQ	

end
