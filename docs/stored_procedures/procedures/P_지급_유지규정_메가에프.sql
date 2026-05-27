

 --  구 vfc -> 신 vfc 이관 2021.03.08 완료 
CREATE PROCEDURE [dbo].[P_지급_유지규정_메가에프] 
      @구분			CHAR(1) = 'I'
	, @SEQ			INT = 0
	, @사업단			VARCHAR(10)	= ''
	, @본부			VARCHAR(10)	= ''
	, @지점			VARCHAR(10)	= ''
	, @센터			VARCHAR(10)	= ''
	, @사원코드		VARCHAR(10)	= ''
	, @보험사코드	VARCHAR(20) = ''
	, @보험사구분	VARCHAR(20) = ''
	, @상품구분		VARCHAR(10) = ''
	, @납입시작		VARCHAR(20) = ''
	, @납입종료		VARCHAR(20) = ''
	, @납입주기		VARCHAR(10)	= ''
	, @상품코드		VARCHAR(20) = ''
	, @상품명		VARCHAR(100) = ''
	, @지급기준		VARCHAR(20)	= ''
	, @수수료직급	VARCHAR(10)	= ''
	, @시작일자		VARCHAR(8)	= ''
	, @종료일자		VARCHAR(8)	= ''
	, @총지급회차	VARCHAR(20)	= ''
	, @총지급율		VARCHAR(20) = ''
	, @선지급월		VARCHAR(20) = ''
	, @연체			VARCHAR(20) = ''
	, @수금이관		VARCHAR(20) = ''
	, @보험보증		VARCHAR(1)	= ''
	, @초회수수료율	VARCHAR(20) = ''
	, @초회지급기준	VARCHAR(20) = ''
	  
	, @지급율01		VARCHAR(20) = ''
	, @지급율02		VARCHAR(20) = ''
	, @지급율03		VARCHAR(20) = ''
	, @지급율04		VARCHAR(20) = ''
	, @지급율05		VARCHAR(20) = ''
	, @지급율06		VARCHAR(20) = ''
	, @지급율07		VARCHAR(20) = ''
	, @지급율08		VARCHAR(20) = ''
	, @지급율09		VARCHAR(20) = ''
	, @지급율10		VARCHAR(20) = ''
	, @지급율11		VARCHAR(20) = ''
	, @지급율12		VARCHAR(20) = ''
	, @지급율13		VARCHAR(20) = ''
	, @지급율14		VARCHAR(20) = ''
	, @지급율15		VARCHAR(20) = ''
	, @지급율16		VARCHAR(20) = ''
	, @지급율17		VARCHAR(20) = ''
	, @지급율18		VARCHAR(20) = ''
	, @지급율19		VARCHAR(20) = ''
	, @지급율20		VARCHAR(20) = ''
	, @지급율21		VARCHAR(20) = ''
	, @지급율22		VARCHAR(20) = ''
	, @지급율23		VARCHAR(20) = ''
	, @지급율24		VARCHAR(20) = ''
	, @지급율25		VARCHAR(20) = ''
	, @지급율26		VARCHAR(20) = ''
	, @지급율27		VARCHAR(20) = ''
	, @지급율28		VARCHAR(20) = ''
	, @지급율29		VARCHAR(20) = ''
	, @지급율30		VARCHAR(20) = ''
	, @지급율31		VARCHAR(20) = ''
	, @지급율32		VARCHAR(20) = ''
	, @지급율33		VARCHAR(20) = ''
	, @지급율34		VARCHAR(20) = ''
	, @지급율35		VARCHAR(20) = ''
	, @지급율36		VARCHAR(20) = ''
	, @지급율37		VARCHAR(20) = ''
	, @지급율38		VARCHAR(20) = ''
	, @지급율39		VARCHAR(20) = ''
	, @지급율40		VARCHAR(20) = ''
	, @지급율41		VARCHAR(20) = ''
	, @지급율42		VARCHAR(20) = ''
	, @지급율43		VARCHAR(20) = ''
	, @지급율44		VARCHAR(20) = ''
	, @지급율45		VARCHAR(20) = ''
	, @지급율46		VARCHAR(20) = ''
	, @지급율47		VARCHAR(20) = ''
	, @지급율48		VARCHAR(20) = ''
	, @지급율49		VARCHAR(20) = ''
	, @지급율50		VARCHAR(20) = ''
	, @지급율51		VARCHAR(20) = ''
	, @지급율52		VARCHAR(20) = ''
	, @지급율53		VARCHAR(20) = ''
	, @지급율54		VARCHAR(20) = ''
	, @지급율55		VARCHAR(20) = ''
	, @지급율56		VARCHAR(20) = ''
	, @지급율57		VARCHAR(20) = ''
	, @지급율58		VARCHAR(20) = ''
	, @지급율59		VARCHAR(20) = ''
	, @지급율60		VARCHAR(20) = ''
	  
	, @종료구분		CHAR(1)		= ''
	, @구분2		VARCHAR(10)	= ''
    , @규정타입적용	VARCHAR(2)	= '' -- Y, ''
    , @규정타입		VARCHAR(20)	= '' 
	, @등록자		VARCHAR(15) = ''
AS
BEGIN
	SET NOCOUNT ON

	declare 
		 @nMsg varchar(100) ,@n납입시작 int   ,@n납입종료 int   ,@n총지급회차 int ,@n총지급율 float ,@n선지급월 int   ,@n연체 float		,@n수금이관 float ,@n초회수수료율 float
	    ,@n지급율01 float	,@n지급율02 float ,@n지급율03 float ,@n지급율04 float ,@n지급율05 float ,@n지급율06 float ,@n지급율07 float ,@n지급율08 float ,@n지급율09 float	,@n지급율10 float
		,@n지급율11 float	,@n지급율12 float ,@n지급율13 float ,@n지급율14 float ,@n지급율15 float ,@n지급율16 float ,@n지급율17 float ,@n지급율18 float ,@n지급율19 float	,@n지급율20 float
		,@n지급율21 float	,@n지급율22 float ,@n지급율23 float ,@n지급율24 float ,@n지급율25 float ,@n지급율26 float ,@n지급율27 float ,@n지급율28 float ,@n지급율29 float	,@n지급율30 float
		,@n지급율31 float	,@n지급율32 float ,@n지급율33 float ,@n지급율34 float ,@n지급율35 float ,@n지급율36 float ,@n지급율37 float ,@n지급율38 float ,@n지급율39 float	,@n지급율40 float
		,@n지급율41 float	,@n지급율42 float ,@n지급율43 float ,@n지급율44 float ,@n지급율45 float ,@n지급율46 float ,@n지급율47 float ,@n지급율48 float ,@n지급율49 float	,@n지급율50 float
		,@n지급율51 float	,@n지급율52 float ,@n지급율53 float ,@n지급율54 float ,@n지급율55 float ,@n지급율56 float ,@n지급율57 float ,@n지급율58 float ,@n지급율59 float	,@n지급율60 float


	IF @구분 = 'I'
	BEGIN
		SET @규정타입적용 = CASE WHEN @규정타입적용 = 'Y' THEN 'Y' ELSE '' END
		SET @규정타입 = CASE WHEN @규정타입적용 = 'Y' THEN ISNULL(@규정타입,'') ELSE '' END

	    --마감일자 재설정 (마감년월 말일자)
        IF LEFT(@종료일자,6) <> '999912'  SET @종료일자 = CONVERT(VARCHAR(8),DATEADD(DAY,-1,DATEADD(MONTH, 1, LEFT(@종료일자,6)+'01')),112);

        IF @규정타입적용 = 'Y' AND @규정타입 = ''
        BEGIN
            SELECT @nMsg  = '초회&유지규정 등록에 실패 하였습니다. - 규정타입미선택'
			RAISERROR(@nMsg,16, 1, '', '', '')
			RETURN
        END -- END OF IF

		BEGIN TRY
			IF @납입시작	 = '' SET @n납입시작	 = 0 ELSE  SET @n납입시작	  = CONVERT(FLOAT,@납입시작)
			IF @납입종료	 = '' SET @n납입종료	 = 0 ELSE  SET @n납입종료	  = CONVERT(FLOAT,@납입종료)
			IF @총지급회차	 = '' SET @n총지급회차   = 0 ELSE  SET @n총지급회차	  = CONVERT(FLOAT,@총지급회차)
			IF @총지급율	 = '' SET @n총지급율	 = 0 ELSE  SET @n총지급율	  = CONVERT(FLOAT,@총지급율)
			IF @선지급월	 = '' SET @n선지급월	 = 0 ELSE  SET @n선지급월	  = CONVERT(FLOAT,@선지급월)
			IF @연체		 = '' SET @n연체		 = 0 ELSE  SET @n연체		  = CONVERT(FLOAT,@연체)
			IF @수금이관	 = '' SET @n수금이관	 = 0 ELSE  SET @n수금이관	  = CONVERT(FLOAT,@수금이관)
			IF @초회수수료율 = '' SET @n초회수수료율 = 0 ELSE  SET @n초회수수료율 = CONVERT(FLOAT,@초회수수료율)

			IF @지급율01 = ''	SET @n지급율01 = 0	ELSE  SET @n지급율01	= CONVERT(FLOAT,@지급율01)
			IF @지급율02 = ''	SET @n지급율02 = 0	ELSE  SET @n지급율02	= CONVERT(FLOAT,@지급율02)
			IF @지급율03 = ''	SET @n지급율03 = 0	ELSE  SET @n지급율03	= CONVERT(FLOAT,@지급율03)
			IF @지급율04 = ''	SET @n지급율04 = 0	ELSE  SET @n지급율04	= CONVERT(FLOAT,@지급율04)
			IF @지급율05 = ''	SET @n지급율05 = 0	ELSE  SET @n지급율05	= CONVERT(FLOAT,@지급율05)
			IF @지급율06 = ''	SET @n지급율06 = 0	ELSE  SET @n지급율06	= CONVERT(FLOAT,@지급율06)
			IF @지급율07 = ''	SET @n지급율07 = 0	ELSE  SET @n지급율07	= CONVERT(FLOAT,@지급율07)
			IF @지급율08 = ''	SET @n지급율08 = 0	ELSE  SET @n지급율08	= CONVERT(FLOAT,@지급율08)
			IF @지급율09 = ''	SET @n지급율09 = 0	ELSE  SET @n지급율09	= CONVERT(FLOAT,@지급율09)
			IF @지급율10 = ''	SET @n지급율10 = 0	ELSE  SET @n지급율10	= CONVERT(FLOAT,@지급율10)
			IF @지급율11 = ''	SET @n지급율11 = 0	ELSE  SET @n지급율11	= CONVERT(FLOAT,@지급율11)
			IF @지급율12 = ''	SET @n지급율12 = 0	ELSE  SET @n지급율12	= CONVERT(FLOAT,@지급율12)
			IF @지급율13 = ''	SET @n지급율13 = 0	ELSE  SET @n지급율13	= CONVERT(FLOAT,@지급율13)
			IF @지급율14 = ''	SET @n지급율14 = 0	ELSE  SET @n지급율14	= CONVERT(FLOAT,@지급율14)
			IF @지급율15 = ''	SET @n지급율15 = 0	ELSE  SET @n지급율15	= CONVERT(FLOAT,@지급율15)
			IF @지급율16 = ''	SET @n지급율16 = 0	ELSE  SET @n지급율16	= CONVERT(FLOAT,@지급율16)
			IF @지급율17 = ''	SET @n지급율17 = 0	ELSE  SET @n지급율17	= CONVERT(FLOAT,@지급율17)
			IF @지급율18 = ''	SET @n지급율18 = 0	ELSE  SET @n지급율18	= CONVERT(FLOAT,@지급율18)
			IF @지급율19 = ''	SET @n지급율19 = 0	ELSE  SET @n지급율19	= CONVERT(FLOAT,@지급율19)
			IF @지급율20 = ''	SET @n지급율20 = 0	ELSE  SET @n지급율20	= CONVERT(FLOAT,@지급율20)
			IF @지급율21 = ''	SET @n지급율21 = 0	ELSE  SET @n지급율21	= CONVERT(FLOAT,@지급율21)
			IF @지급율22 = ''	SET @n지급율22 = 0	ELSE  SET @n지급율22	= CONVERT(FLOAT,@지급율22)
			IF @지급율23 = ''	SET @n지급율23 = 0	ELSE  SET @n지급율23	= CONVERT(FLOAT,@지급율23)
			IF @지급율24 = ''	SET @n지급율24 = 0	ELSE  SET @n지급율24	= CONVERT(FLOAT,@지급율24)
			IF @지급율25 = ''	SET @n지급율25 = 0	ELSE  SET @n지급율25	= CONVERT(FLOAT,@지급율25)
			IF @지급율26 = ''	SET @n지급율26 = 0	ELSE  SET @n지급율26	= CONVERT(FLOAT,@지급율26)
			IF @지급율27 = ''	SET @n지급율27 = 0	ELSE  SET @n지급율27	= CONVERT(FLOAT,@지급율27)
			IF @지급율28 = ''	SET @n지급율28 = 0	ELSE  SET @n지급율28	= CONVERT(FLOAT,@지급율28)
			IF @지급율29 = ''	SET @n지급율29 = 0	ELSE  SET @n지급율29	= CONVERT(FLOAT,@지급율29)
			IF @지급율30 = ''	SET @n지급율30 = 0	ELSE  SET @n지급율30	= CONVERT(FLOAT,@지급율30)
			IF @지급율31 = ''	SET @n지급율31 = 0	ELSE  SET @n지급율31	= CONVERT(FLOAT,@지급율31)
			IF @지급율32 = ''	SET @n지급율32 = 0	ELSE  SET @n지급율32	= CONVERT(FLOAT,@지급율32)
			IF @지급율33 = ''	SET @n지급율33 = 0	ELSE  SET @n지급율33	= CONVERT(FLOAT,@지급율33)
			IF @지급율34 = ''	SET @n지급율34 = 0	ELSE  SET @n지급율34	= CONVERT(FLOAT,@지급율34)
			IF @지급율35 = ''	SET @n지급율35 = 0	ELSE  SET @n지급율35	= CONVERT(FLOAT,@지급율35)
			IF @지급율36 = ''	SET @n지급율36 = 0	ELSE  SET @n지급율36	= CONVERT(FLOAT,@지급율36)
			IF @지급율37 = ''	SET @n지급율37 = 0	ELSE  SET @n지급율37	= CONVERT(FLOAT,@지급율37)
			IF @지급율38 = ''	SET @n지급율38 = 0	ELSE  SET @n지급율38	= CONVERT(FLOAT,@지급율38)
			IF @지급율39 = ''	SET @n지급율39 = 0	ELSE  SET @n지급율39	= CONVERT(FLOAT,@지급율39)
			IF @지급율40 = ''	SET @n지급율40 = 0	ELSE  SET @n지급율40	= CONVERT(FLOAT,@지급율40)
			IF @지급율41 = ''	SET @n지급율41 = 0	ELSE  SET @n지급율41	= CONVERT(FLOAT,@지급율41)
			IF @지급율42 = ''	SET @n지급율42 = 0	ELSE  SET @n지급율42	= CONVERT(FLOAT,@지급율42)
			IF @지급율43 = ''	SET @n지급율43 = 0	ELSE  SET @n지급율43	= CONVERT(FLOAT,@지급율43)
			IF @지급율44 = ''	SET @n지급율44 = 0	ELSE  SET @n지급율44	= CONVERT(FLOAT,@지급율44)
			IF @지급율45 = ''	SET @n지급율45 = 0	ELSE  SET @n지급율45	= CONVERT(FLOAT,@지급율45)
			IF @지급율46 = ''	SET @n지급율46 = 0	ELSE  SET @n지급율46	= CONVERT(FLOAT,@지급율46)
			IF @지급율47 = ''	SET @n지급율47 = 0	ELSE  SET @n지급율47	= CONVERT(FLOAT,@지급율47)
			IF @지급율48 = ''	SET @n지급율48 = 0	ELSE  SET @n지급율48	= CONVERT(FLOAT,@지급율48)
			IF @지급율49 = ''	SET @n지급율49 = 0	ELSE  SET @n지급율49	= CONVERT(FLOAT,@지급율49)
			IF @지급율50 = ''	SET @n지급율50 = 0	ELSE  SET @n지급율50	= CONVERT(FLOAT,@지급율50)
			IF @지급율51 = ''	SET @n지급율51 = 0	ELSE  SET @n지급율51	= CONVERT(FLOAT,@지급율51)
			IF @지급율52 = ''	SET @n지급율52 = 0	ELSE  SET @n지급율52	= CONVERT(FLOAT,@지급율52)
			IF @지급율53 = ''	SET @n지급율53 = 0	ELSE  SET @n지급율53	= CONVERT(FLOAT,@지급율53)
			IF @지급율54 = ''	SET @n지급율54 = 0	ELSE  SET @n지급율54	= CONVERT(FLOAT,@지급율54)
			IF @지급율55 = ''	SET @n지급율55 = 0	ELSE  SET @n지급율55	= CONVERT(FLOAT,@지급율55)
			IF @지급율56 = ''	SET @n지급율56 = 0	ELSE  SET @n지급율56	= CONVERT(FLOAT,@지급율56)
			IF @지급율57 = ''	SET @n지급율57 = 0	ELSE  SET @n지급율57	= CONVERT(FLOAT,@지급율57)
			IF @지급율58 = ''	SET @n지급율58 = 0	ELSE  SET @n지급율58	= CONVERT(FLOAT,@지급율58)
			IF @지급율59 = ''	SET @n지급율59 = 0	ELSE  SET @n지급율59	= CONVERT(FLOAT,@지급율59)
			IF @지급율60 = ''	SET @n지급율60 = 0	ELSE  SET @n지급율60	= CONVERT(FLOAT,@지급율60)
		END TRY
		BEGIN CATCH
		    SELECT @nMsg  = '초회&유지규정 등록에 실패 하였습니다.'
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		END CATCH

		SELECT	@보험사구분 = CASE  WHEN STR_RELATION2 = 'L' THEN '생보'
									WHEN STR_RELATION2 = 'N' THEN '손보'
									ELSE ''
							  END
		FROM	SY_HRCODE (NOLOCK)
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE = @보험사코드


		UPDATE	A 
		SET		본부			= @사업단			
				,지사			= @본부
				,지점			= @지점
				,센터			= @센터
				,사원코드		= @사원코드
				,보험사코드		= @보험사코드
				,보험사구분		= @보험사구분
				,상품구분		= @상품구분
				,납입시작		= @n납입시작
				,납입종료		= @n납입종료
				,납입주기		= @납입주기
				,상품코드		= @상품코드
				,상품명			= @상품명
				,지급기준		= @지급기준
				,수수료직급		= @수수료직급
				,시작일자		= @시작일자
				,종료일자		= @종료일자
				,총지급회차		= @n총지급회차
				,총지급율		= @n총지급율
				,선지급월		= @n선지급월
				,연체			= @n연체
				,수금이관		= @n수금이관	
				,보험보증		= @보험보증
				,초회수수료율	= @n초회수수료율
				,초회지급기준	= @초회지급기준
				,지급율01		= @n지급율01 
				,지급율02		= @n지급율02
				,지급율03		= @n지급율03
				,지급율04		= @n지급율04
				,지급율05		= @n지급율05
				,지급율06		= @n지급율06
				,지급율07		= @n지급율07
				,지급율08		= @n지급율08
				,지급율09		= @n지급율09
				,지급율10		= @n지급율10
				,지급율11		= @n지급율11
				,지급율12		= @n지급율12
				,지급율13		= @n지급율13 
				,지급율14		= @n지급율14
				,지급율15		= @n지급율15
				,지급율16		= @n지급율16
				,지급율17		= @n지급율17
				,지급율18		= @n지급율18
				,지급율19		= @n지급율19
				,지급율20		= @n지급율20
				,지급율21		= @n지급율21
				,지급율22		= @n지급율22
				,지급율23		= @n지급율23
				,지급율24		= @n지급율24
				,지급율25		= @n지급율25 
				,지급율26		= @n지급율26
				,지급율27		= @n지급율27
				,지급율28		= @n지급율28
				,지급율29		= @n지급율29
				,지급율30		= @n지급율30
				,지급율31		= @n지급율31
				,지급율32		= @n지급율32
				,지급율33		= @n지급율33
				,지급율34		= @n지급율34
				,지급율35		= @n지급율35
				,지급율36		= @n지급율36
				,지급율37		= @n지급율37
				,지급율38		= @n지급율38
				,지급율39		= @n지급율39
				,지급율40		= @n지급율40
				,지급율41		= @n지급율41
				,지급율42		= @n지급율42
				,지급율43		= @n지급율43
				,지급율44		= @n지급율44
				,지급율45		= @n지급율45
				,지급율46		= @n지급율46
				,지급율47		= @n지급율47
				,지급율48		= @n지급율48
				,지급율49		= @n지급율49
				,지급율50		= @n지급율50
				,지급율51		= @n지급율51
				,지급율52		= @n지급율52
				,지급율53		= @n지급율53
				,지급율54		= @n지급율54
				,지급율55		= @n지급율55
				,지급율56		= @n지급율56
				,지급율57		= @n지급율57
				,지급율58		= @n지급율58
				,지급율59		= @n지급율59
				,지급율60		= @n지급율60

				,종료구분		= ISNULL(@종료구분,'N')
				,구분			= @구분2

				,규정타입적용	= @규정타입적용
				,규정타입		= @규정타입

				,수정자			= @등록자
				,수정일자		= GETDATE()
		FROM	지급_유지규정_메가에프 AS A
		WHERE	SEQ = @SEQ

		

		IF @@ROWCOUNT = 0
		BEGIN
			INSERT INTO 지급_유지규정_메가에프 (본부 ,지사 ,지점 ,센터 ,사원코드 ,보험사코드 ,보험사구분
				,상품구분 ,납입시작 ,납입종료	,납입주기 ,상품코드 ,상품명 ,지급기준 ,수수료직급
				,시작일자 ,종료일자 ,총지급회차 ,총지급율 ,선지급월 ,연체   ,수금이관 ,보험보증 ,초회수수료율 ,초회지급기준
				,지급율01 ,지급율02 ,지급율03   ,지급율04 ,지급율05 ,지급율06 ,지급율07 ,지급율08 ,지급율09 ,지급율10 ,지급율11 ,지급율12
				,지급율13 ,지급율14 ,지급율15   ,지급율16 ,지급율17 ,지급율18 ,지급율19 ,지급율20 ,지급율21 ,지급율22 ,지급율23 ,지급율24
				,지급율25 ,지급율26 ,지급율27   ,지급율28 ,지급율29 ,지급율30 ,지급율31 ,지급율32 ,지급율33 ,지급율34 ,지급율35 ,지급율36
				,지급율37 ,지급율38 ,지급율39   ,지급율40 ,지급율41 ,지급율42 ,지급율43 ,지급율44 ,지급율45 ,지급율46 ,지급율47 ,지급율48
				,지급율49 ,지급율50 ,지급율51   ,지급율52 ,지급율53 ,지급율54 ,지급율55 ,지급율56 ,지급율57 ,지급율58 ,지급율59 ,지급율60
				,종료구분 ,구분		,규정타입적용 ,규정타입 ,등록자 ,수정자
			) VALUES (@사업단 ,@본부 ,@지점 ,@센터 ,@사원코드 ,@보험사코드 ,@보험사구분
				,@상품구분	,@n납입시작 ,@n납입종료	  ,@납입주기  ,@상품코드  ,@상품명 ,@지급기준  ,@수수료직급
				,@시작일자	,@종료일자  ,@n총지급회차 ,@n총지급율 ,@n선지급월 ,@n연체  ,@n수금이관 ,@보험보증 ,@n초회수수료율 ,@초회지급기준
				,@n지급율01 ,@n지급율02 ,@n지급율03   ,@n지급율04 ,@n지급율05 ,@n지급율06 ,@n지급율07 ,@n지급율08 ,@n지급율09 ,@n지급율10 ,@n지급율11 ,@n지급율12
				,@n지급율13 ,@n지급율14 ,@n지급율15   ,@n지급율16 ,@n지급율17 ,@n지급율18 ,@n지급율19 ,@n지급율20 ,@n지급율21 ,@n지급율22 ,@n지급율23 ,@n지급율24
				,@n지급율25 ,@n지급율26 ,@n지급율27   ,@n지급율28 ,@n지급율29 ,@n지급율30 ,@n지급율31 ,@n지급율32 ,@n지급율33 ,@n지급율34 ,@n지급율35 ,@n지급율36
				,@n지급율37 ,@n지급율38 ,@n지급율39   ,@n지급율40 ,@n지급율41 ,@n지급율42 ,@n지급율43 ,@n지급율44 ,@n지급율45 ,@n지급율46 ,@n지급율47 ,@n지급율48
				,@n지급율49 ,@n지급율50 ,@n지급율51   ,@n지급율52 ,@n지급율53 ,@n지급율54 ,@n지급율55 ,@n지급율56 ,@n지급율57 ,@n지급율58 ,@n지급율59 ,@n지급율60
				,ISNULL(@종료구분,'N')  ,@구분2 ,@규정타입적용 ,@규정타입 ,@등록자 ,@등록자)
		END
	END -- END OF IF @구분 : I
 	
	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	지급_유지규정_메가에프 AS A
		WHERE	SEQ = @SEQ	
	END -- END OF IF @구분 : D
END
