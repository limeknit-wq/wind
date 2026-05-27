-- 신전산 MegaNet 반영 완료 
CREATE proc [dbo].[P_지급_환수규정]
     @구분		char(1) = 'I'
    ,@SEQ       int     =0
	,@본부		varchar(10) =''
	,@지사		varchar(10) =''
	,@지점		varchar(10) =''
	,@보험사코드	varchar(20) ='' 
	,@보험사구분	varchar(6)	=''
	,@상품구분	varchar(10)	=''
	,@직급		varchar(10) =''
	,@시작일자	varchar(8)	=''
	,@종료일자	varchar(8) 	=''
	,@지급구분	varchar(10) =''
	,@환수율2	varchar(20) = ''
	,@환수율3	varchar(20) = ''
	,@환수율4	varchar(20) = ''
	,@환수율5	varchar(20) = ''
	,@환수율6	varchar(20) = ''
	,@환수율7	varchar(20) = ''
	,@환수율8	varchar(20) = ''
	,@환수율9	varchar(20) = ''
	,@환수율10	varchar(20) = ''
	,@환수율11	varchar(20) = ''
	,@환수율12	varchar(20) = ''
	,@환수율13	varchar(20) = ''
	,@환수율14	varchar(20) = ''
	,@환수율15	varchar(20) = ''
	,@환수율16	varchar(20) = ''
	,@환수율17	varchar(20) = ''
	,@환수율18	varchar(20) = ''
	,@환수율19	varchar(20) = ''
	,@환수율20	varchar(20) = ''
	,@환수율21	varchar(20) = ''
	,@환수율22	varchar(20) = ''
	,@환수율23	varchar(20) = ''
	,@환수율24	varchar(20) = ''
	,@비고	    varchar(100) =''
	,@종료구분	char(1)  =''
	,@등록자	    varchar(15)  =''
  as
begin
	set nocount on  

	declare
		 @n환수율2	float
		,@n환수율3	float
		,@n환수율4	float
		,@n환수율5	float
		,@n환수율6	float
		,@n환수율7	float
		,@n환수율8	float
		,@n환수율9	float
		,@n환수율10	float
		,@n환수율11	float
		,@n환수율12	float
		,@n환수율13	float
		,@n환수율14	float
		,@n환수율15	float
		,@n환수율16	float
		,@n환수율17	float
		,@n환수율18	float
		,@n환수율19	float
		,@n환수율20	float
		,@n환수율21	float
		,@n환수율22	float
		,@n환수율23	float
		,@n환수율24	float
		,@nMsg varchar(200)

  	
	if @구분 = 'I'
    begin
		begin TRY
			IF @n환수율2 = ''	SET @n환수율2 = 0	ELSE  SET @n환수율2	= CONVERT(float,@환수율2)
			IF @n환수율3 = ''	SET @n환수율3 = 0	ELSE  SET @n환수율3	= CONVERT(float,@환수율3)
			IF @n환수율4 = ''	SET @n환수율4 = 0	ELSE  SET @n환수율4	= CONVERT(float,@환수율4)
			IF @n환수율5 = ''	SET @n환수율5 = 0	ELSE  SET @n환수율5	= CONVERT(float,@환수율5)
			IF @n환수율6 = ''	SET @n환수율6 = 0	ELSE  SET @n환수율6	= CONVERT(float,@환수율6)
			IF @n환수율7 = ''	SET @n환수율7 = 0	ELSE  SET @n환수율7	= CONVERT(float,@환수율7)
			IF @n환수율8 = ''	SET @n환수율8 = 0	ELSE  SET @n환수율8	= CONVERT(float,@환수율8)
			IF @n환수율9 = ''	SET @n환수율9 = 0	ELSE  SET @n환수율9	= CONVERT(float,@환수율9)
			IF @n환수율10 = ''	SET @n환수율10 = 0	ELSE  SET @n환수율10	= CONVERT(float,@환수율10)
			IF @n환수율11 = ''	SET @n환수율11 = 0	ELSE  SET @n환수율11	= CONVERT(float,@환수율11)
			IF @n환수율12 = ''	SET @n환수율12 = 0	ELSE  SET @n환수율12	= CONVERT(float,@환수율12)
			IF @n환수율13 = ''	SET @n환수율13 = 0	ELSE  SET @n환수율13	= CONVERT(float,@환수율13)
			IF @n환수율14 = ''	SET @n환수율14 = 0	ELSE  SET @n환수율14	= CONVERT(float,@환수율14)
			IF @n환수율15 = ''	SET @n환수율15 = 0	ELSE  SET @n환수율15	= CONVERT(float,@환수율15)
			IF @n환수율16 = ''	SET @n환수율16 = 0	ELSE  SET @n환수율16	= CONVERT(float,@환수율16)
			IF @n환수율17 = ''	SET @n환수율17 = 0	ELSE  SET @n환수율17	= CONVERT(float,@환수율17)
			IF @n환수율18 = ''	SET @n환수율18 = 0	ELSE  SET @n환수율18	= CONVERT(float,@환수율18)
			IF @n환수율19 = ''	SET @n환수율19 = 0	ELSE  SET @n환수율19	= CONVERT(float,@환수율19)
			IF @n환수율20 = ''	SET @n환수율20 = 0	ELSE  SET @n환수율20	= CONVERT(float,@환수율20)
			IF @n환수율21 = ''	SET @n환수율21 = 0	ELSE  SET @n환수율21	= CONVERT(float,@환수율21)
			IF @n환수율22 = ''	SET @n환수율22 = 0	ELSE  SET @n환수율22	= CONVERT(float,@환수율22)
			IF @n환수율23 = ''	SET @n환수율23 = 0	ELSE  SET @n환수율23	= CONVERT(float,@환수율23)
			IF @n환수율24 = ''	SET @n환수율24 = 0	ELSE  SET @n환수율24	= CONVERT(float,@환수율24)
		end TRY
		begin CATCH
		    SELECT @nMsg  = '환수규정 등록에 실패 하였습니다.'
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		end CATCH

		update a set  
			 본부		= @본부
			,지사		= @지사
			,지점		= @지점
			,보험사코드	= @보험사코드
			,보험사구분	= @보험사구분
			,상품구분	= @상품구분
			,직급		= @직급
			,시작일자	= @시작일자
			,종료일자	= @종료일자
			,지급구분	= @지급구분
			,환수율2	    = @n환수율2
			,환수율3	    = @n환수율3
			,환수율4	    = @n환수율4
			,환수율5	    = @n환수율5
			,환수율6	    = @n환수율6
			,환수율7	    = @n환수율7
			,환수율8	    = @n환수율8
			,환수율9	    = @n환수율9
			,환수율10	= @n환수율10
			,환수율11	= @n환수율11
			,환수율12	= @n환수율12
			,환수율13	= @n환수율13
			,환수율14	= @n환수율14
			,환수율15	= @n환수율15
			,환수율16	= @n환수율16
			,환수율17	= @n환수율17
			,환수율18	= @n환수율18		
			,환수율19	= @n환수율19
			,환수율20	= @n환수율20
			,환수율21	= @n환수율21
			,환수율22	= @n환수율22
			,환수율23	= @n환수율23
			,환수율24	= @n환수율24
			,비고	    = @비고
			,종료구분	= @종료구분
			,등록자	    = @등록자	   
		from	지급_환수규정 a
		where	SEQ = @SEQ
	  
	  if @@ROWCOUNT = 0 
	      insert into 지급_환수규정(본부,지사,지점,보험사코드,보험사구분,상품구분,직급,시작일자,종료일자,지급구분
								  ,환수율2,환수율3,환수율4,환수율5,환수율6,환수율7,환수율8,환수율9,환수율10
								  ,환수율11,환수율12,환수율13,환수율14,환수율15,환수율16,환수율17,환수율18
								  ,환수율19,환수율20,환수율21,환수율22,환수율23,환수율24
								  ,비고,종료구분,등록자)
		  values(@본부,@지사,@지점,@보험사코드,@보험사구분,@상품구분,@직급,@시작일자,@종료일자,@지급구분
				,@n환수율2,@n환수율3,@n환수율4,@n환수율5,@n환수율6,@n환수율7,@n환수율8,@n환수율9,@n환수율10
				,@n환수율11,@n환수율12,@n환수율13,@n환수율14,@n환수율15,@n환수율16,@n환수율17,@n환수율18
				,@n환수율19,@n환수율20,@n환수율21,@n환수율22,@n환수율23,@n환수율24
				,@비고,@종료구분, @등록자)
	end	 
	
	if @구분 = 'D'
		delete 지급_환수규정 where SEQ = @SEQ	

end
