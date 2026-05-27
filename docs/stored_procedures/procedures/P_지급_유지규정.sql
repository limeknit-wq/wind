
 -- 신전산 MegaNet 반영 완료 
CREATE proc [dbo].[P_지급_유지규정] 
    @구분			char(1) = 'I'
    ,@SEQ			int = 0
    ,@본부			varchar(10)	= ''
    ,@지사			varchar(10)	= ''
    ,@지점			varchar(10)	= ''
    ,@보험사코드		varchar(20) = ''
    ,@보험사구분		varchar(20) = ''
    ,@상품구분		varchar(10) = ''
    ,@납입시작		varchar(20) = ''
    ,@납입종료		varchar(20) = ''
    ,@납입주기		varchar(10)	= ''
    ,@상품코드		varchar(20) = ''
    ,@상품명			varchar(100) = ''
    ,@지급기준		varchar(20)	= ''
	,@수수료직급		varchar(10)	= ''
    ,@시작일자		varchar(8)	= ''
    ,@종료일자		varchar(8)	= ''
    ,@총지급회차		varchar(20)	= ''
    ,@총지급율		varchar(20) = ''
    ,@선지급월		varchar(20) = ''
    ,@연체			varchar(20) = ''
    ,@수금이관		varchar(20) = ''
    ,@보험보증		varchar(1)	= ''
    ,@초회수수료율	varchar(20) = ''
	,@초회지급기준   varchar(20) = ''

    ,@지급율01	varchar(20) = ''
	,@지급율02	varchar(20) = ''
	,@지급율03	varchar(20) = ''
	,@지급율04	varchar(20) = ''
	,@지급율05	varchar(20) = ''
	,@지급율06	varchar(20) = ''
	,@지급율07	varchar(20) = ''
	,@지급율08	varchar(20) = ''
	,@지급율09	varchar(20) = ''
	,@지급율10	varchar(20) = ''
	,@지급율11	varchar(20) = ''
	,@지급율12	varchar(20) = ''
	,@지급율13	varchar(20) = ''
	,@지급율14	varchar(20) = ''
	,@지급율15	varchar(20) = ''
	,@지급율16	varchar(20) = ''
	,@지급율17	varchar(20) = ''
	,@지급율18	varchar(20) = ''
	,@지급율19	varchar(20) = ''
	,@지급율20	varchar(20) = ''
	,@지급율21	varchar(20) = ''
	,@지급율22	varchar(20) = ''
	,@지급율23	varchar(20) = ''
	,@지급율24	varchar(20) = ''
	,@지급율25	varchar(20) = ''
	,@지급율26	varchar(20) = ''
	,@지급율27	varchar(20) = ''
	,@지급율28	varchar(20) = ''
	,@지급율29	varchar(20) = ''
	,@지급율30	varchar(20) = ''
	,@지급율31	varchar(20) = ''
	,@지급율32	varchar(20) = ''
	,@지급율33	varchar(20) = ''
	,@지급율34	varchar(20) = ''
	,@지급율35	varchar(20) = ''
	,@지급율36	varchar(20) = ''
		
    ,@종료구분	char(1)		= ''
	,@구분2     varchar(10)	= ''
    ,@등록자	    varchar(15) =''
as
begin
	set nocount on

	declare 
		 @nMsg varchar(100)
		,@n납입시작		int
	    ,@n납입종료		int 
	    ,@n총지급회차	int
	    ,@n총지급율		float
	    ,@n선지급월		int
	    ,@n연체			float
	    ,@n수금이관		float
	    ,@n초회수수료율	float

	    ,@n지급율01 float 
		,@n지급율02 float 
		,@n지급율03 float 	
		,@n지급율04 float 	
		,@n지급율05 float 	
		,@n지급율06 float 	
		,@n지급율07 float 	
		,@n지급율08 float 	
		,@n지급율09 float 	
		,@n지급율10 float 	
		,@n지급율11 float 	
		,@n지급율12 float 	
		,@n지급율13 float  
		,@n지급율14 float 	
		,@n지급율15 float 	
		,@n지급율16 float 	
		,@n지급율17 float 	
		,@n지급율18 float 	
		,@n지급율19 float 	
		,@n지급율20 float 	
		,@n지급율21 float 	
		,@n지급율22 float 	
		,@n지급율23 float 	
		,@n지급율24 float 	
		,@n지급율25 float  
		,@n지급율26 float 	
		,@n지급율27 float 	
		,@n지급율28 float 	
		,@n지급율29 float 	
		,@n지급율30 float 	
		,@n지급율31 float 	
		,@n지급율32 float 	
		,@n지급율33 float 	
		,@n지급율34 float 	
		,@n지급율35 float 	
		,@n지급율36 float 	


	if @구분 = 'I'
	begin
		begin TRY
			IF @n납입시작		= ''	SET @n납입시작	= 0	ELSE  SET @n납입시작		= CONVERT(float,@납입시작)
			IF @n납입종료		= ''	SET @n납입종료	= 0	ELSE  SET @n납입종료		= CONVERT(float,@납입종료)
			IF @n총지급회차		= ''	SET @n총지급회차	= 0	ELSE  SET @n총지급회차	= CONVERT(float,@총지급회차)
			IF @n총지급율		= ''	SET @n총지급율	= 0	ELSE  SET @n총지급율		= CONVERT(float,@총지급율)
			IF @n선지급월		= ''	SET @n선지급월	= 0	ELSE  SET @n선지급월		= CONVERT(float,@선지급월)
			IF @n연체			= ''	SET @n연체		= 0	ELSE  SET @n연체			= CONVERT(float,@연체)
			IF @n수금이관		= ''	SET @n수금이관	= 0	ELSE  SET @n수금이관		= CONVERT(float,@수금이관)

			IF @n초회수수료율	= ''	SET @n초회수수료율 = 0	ELSE  SET @n초회수수료율	= CONVERT(float,@초회수수료율)

			IF @지급율01 = ''	SET @n지급율01 = 0	ELSE  SET @n지급율01	= CONVERT(float,@지급율01)
			IF @지급율02 = ''	SET @n지급율02 = 0	ELSE  SET @n지급율02	= CONVERT(float,@지급율02)
			IF @지급율03 = ''	SET @n지급율03 = 0	ELSE  SET @n지급율03	= CONVERT(float,@지급율03)
			IF @지급율04 = ''	SET @n지급율04 = 0	ELSE  SET @n지급율04	= CONVERT(float,@지급율04)
			IF @지급율05 = ''	SET @n지급율05 = 0	ELSE  SET @n지급율05	= CONVERT(float,@지급율05)
			IF @지급율06 = ''	SET @n지급율06 = 0	ELSE  SET @n지급율06	= CONVERT(float,@지급율06)
			IF @지급율07 = ''	SET @n지급율07 = 0	ELSE  SET @n지급율07	= CONVERT(float,@지급율07)
			IF @지급율08 = ''	SET @n지급율08 = 0	ELSE  SET @n지급율08	= CONVERT(float,@지급율08)
			IF @지급율09 = ''	SET @n지급율09 = 0	ELSE  SET @n지급율09	= CONVERT(float,@지급율09)
			IF @지급율10 = ''	SET @n지급율10 = 0	ELSE  SET @n지급율10	= CONVERT(float,@지급율10)
			IF @지급율11 = ''	SET @n지급율11 = 0	ELSE  SET @n지급율11	= CONVERT(float,@지급율11)
			IF @지급율12 = ''	SET @n지급율12 = 0	ELSE  SET @n지급율12	= CONVERT(float,@지급율12)
			IF @지급율13 = ''	SET @n지급율13 = 0	ELSE  SET @n지급율13	= CONVERT(float,@지급율13)
			IF @지급율14 = ''	SET @n지급율14 = 0	ELSE  SET @n지급율14	= CONVERT(float,@지급율14)
			IF @지급율15 = ''	SET @n지급율15 = 0	ELSE  SET @n지급율15	= CONVERT(float,@지급율15)
			IF @지급율16 = ''	SET @n지급율16 = 0	ELSE  SET @n지급율16	= CONVERT(float,@지급율16)
			IF @지급율17 = ''	SET @n지급율17 = 0	ELSE  SET @n지급율17	= CONVERT(float,@지급율17)
			IF @지급율18 = ''	SET @n지급율18 = 0	ELSE  SET @n지급율18	= CONVERT(float,@지급율18)
			IF @지급율19 = ''	SET @n지급율19 = 0	ELSE  SET @n지급율19	= CONVERT(float,@지급율19)
			IF @지급율20 = ''	SET @n지급율20 = 0	ELSE  SET @n지급율20	= CONVERT(float,@지급율20)
			IF @지급율21 = ''	SET @n지급율21 = 0	ELSE  SET @n지급율21	= CONVERT(float,@지급율21)
			IF @지급율22 = ''	SET @n지급율22 = 0	ELSE  SET @n지급율22	= CONVERT(float,@지급율22)
			IF @지급율23 = ''	SET @n지급율23 = 0	ELSE  SET @n지급율23	= CONVERT(float,@지급율23)
			IF @지급율24 = ''	SET @n지급율24 = 0	ELSE  SET @n지급율24	= CONVERT(float,@지급율24)
			IF @지급율25 = ''	SET @n지급율25 = 0	ELSE  SET @n지급율25	= CONVERT(float,@지급율25)
			IF @지급율26 = ''	SET @n지급율26 = 0	ELSE  SET @n지급율26	= CONVERT(float,@지급율26)
			IF @지급율27 = ''	SET @n지급율27 = 0	ELSE  SET @n지급율27	= CONVERT(float,@지급율27)
			IF @지급율28 = ''	SET @n지급율28 = 0	ELSE  SET @n지급율28	= CONVERT(float,@지급율28)
			IF @지급율29 = ''	SET @n지급율29 = 0	ELSE  SET @n지급율29	= CONVERT(float,@지급율29)
			IF @지급율30 = ''	SET @n지급율30 = 0	ELSE  SET @n지급율30	= CONVERT(float,@지급율30)
			IF @지급율31 = ''	SET @n지급율31 = 0	ELSE  SET @n지급율31	= CONVERT(float,@지급율31)
			IF @지급율32 = ''	SET @n지급율32 = 0	ELSE  SET @n지급율32	= CONVERT(float,@지급율32)
			IF @지급율33 = ''	SET @n지급율33 = 0	ELSE  SET @n지급율33	= CONVERT(float,@지급율33)
			IF @지급율34 = ''	SET @n지급율34 = 0	ELSE  SET @n지급율34	= CONVERT(float,@지급율34)
			IF @지급율35 = ''	SET @n지급율35 = 0	ELSE  SET @n지급율35	= CONVERT(float,@지급율35)
			IF @지급율36 = ''	SET @n지급율36 = 0	ELSE  SET @n지급율36	= CONVERT(float,@지급율36)

		end TRY
		begin CATCH
		    SELECT @nMsg  = '초회&유지규정 등록에 실패 하였습니다.'
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		end CATCH

		SELECT	@보험사구분 = CASE  WHEN STR_RELATION2 = 'L' THEN '생보'
									WHEN STR_RELATION2 = 'N' THEN '손보'
									ELSE ''
							  END
		FROM	SY_HRCODE (NOLOCK)
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE = @보험사코드

		update	a 
		set		 본부		= @본부			
				,지사		= @지사
				,지점		= @지점
				,보험사코드	= @보험사코드
				,보험사구분	= @보험사구분
				,상품구분	= @상품구분
				,납입시작	= @n납입시작
				,납입종료	= @n납입종료
				,납입주기	= @납입주기
				,상품코드	= @상품코드
				,상품명	    = @상품명
				,지급기준	= @지급기준
				,수수료직급	= @수수료직급
				,시작일자	= @시작일자
				,종료일자	= @종료일자
				,총지급회차	= @n총지급회차
				,총지급율	= @n총지급율
				,선지급월	= @n선지급월
				,연체	    = @n연체
				,수금이관	= @n수금이관	
				,보험보증	= @보험보증
				,초회수수료율 = @n초회수수료율
				,초회지급기준 = @초회지급기준
				,지급율01 = @n지급율01 
				,지급율02 = @n지급율02
				,지급율03 = @n지급율03
				,지급율04 = @n지급율04
				,지급율05 = @n지급율05
				,지급율06 = @n지급율06
				,지급율07 = @n지급율07
				,지급율08 = @n지급율08
				,지급율09 = @n지급율09
				,지급율10 = @n지급율10
				,지급율11 = @n지급율11
				,지급율12 = @n지급율12
				,지급율13 = @n지급율13 
				,지급율14 = @n지급율14
				,지급율15 = @n지급율15
				,지급율16 = @n지급율16
				,지급율17 = @n지급율17
				,지급율18 = @n지급율18
				,지급율19 = @n지급율19
				,지급율20 = @n지급율20
				,지급율21 = @n지급율21
				,지급율22 = @n지급율22
				,지급율23 = @n지급율23
				,지급율24 = @n지급율24
				,지급율25 = @n지급율25 
				,지급율26 = @n지급율26
				,지급율27 = @n지급율27
				,지급율28 = @n지급율28
				,지급율29 = @n지급율29
				,지급율30 = @n지급율30
				,지급율31 = @n지급율31
				,지급율32 = @n지급율32
				,지급율33 = @n지급율33
				,지급율34 = @n지급율34
				,지급율35 = @n지급율35
				,지급율36 = @n지급율36

				,종료구분	= isnull(@종료구분,'N')
				,구분		= @구분2
				,등록자	    = @등록자	  
		from 지급_유지규정 a	  
		where SEQ = @SEQ

		if @@ROWCOUNT = 0 
			insert into 지급_유지규정(본부, 지사, 지점, 보험사코드, 보험사구분, 상품구분, 납입시작,납입종료,납입주기, 상품코드, 상품명, 지급기준,수수료직급,
		    		                 시작일자, 종료일자, 총지급회차, 총지급율, 선지급월, 연체, 수금이관, 보험보증, 초회수수료율,초회지급기준,
									 지급율01,지급율02,지급율03,지급율04,지급율05,지급율06,지급율07,지급율08,지급율09,지급율10,
									 지급율11,지급율12,지급율13,지급율14,지급율15,지급율16,지급율17,지급율18,지급율19,지급율20,
									 지급율21,지급율22,지급율23,지급율24,지급율25,지급율26,지급율27,지급율28,지급율29,지급율30,
									 지급율31,지급율32,지급율33,지급율34,지급율35,지급율36,									 
									 종료구분, 구분, 등록자)	   
                values (@본부,@지사,@지점,@보험사코드,@보험사구분,@상품구분,@n납입시작,@n납입종료,@납입주기, @상품코드, @상품명, @지급기준,@수수료직급
		    		   ,@시작일자,@종료일자,@n총지급회차,@n총지급율,@n선지급월,@n연체,@n수금이관,@보험보증,@n초회수수료율,@초회지급기준
					   ,@n지급율01,@n지급율02,@n지급율03,@n지급율04,@n지급율05,@n지급율06,@n지급율07,@n지급율08,@n지급율09,@n지급율10
					   ,@n지급율11,@n지급율12,@n지급율13,@n지급율14,@n지급율15,@n지급율16,@n지급율17,@n지급율18,@n지급율19,@n지급율20
                       ,@n지급율21,@n지급율22,@n지급율23,@n지급율24,@n지급율25,@n지급율26,@n지급율27,@n지급율28,@n지급율29,@n지급율30
					   ,@n지급율31,@n지급율32,@n지급율33,@n지급율34,@n지급율35,@n지급율36
                       ,isnull(@종료구분,'N'),  @구분2, @등록자)

	end -- end of @구분=I

 	
	if @구분 = 'D'
	begin
		delete 	지급_유지규정 where SEQ = @SEQ	
	end

end
