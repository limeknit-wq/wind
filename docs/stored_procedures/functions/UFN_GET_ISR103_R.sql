-- Type: SQL_TABLE_VALUED_FUNCTION


/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	지사수수료>원수사별 업적 및 수수료(세부)>동양생명 : 업적부문 - 2-13유지율(%) R114, 지표값 R123, 가삭감율(%) R121, 14-25유지율(%) R116

-- 변경이력	: 
-- 참고사항	: 

-- 구 PROC : SELECT * FROM [dbo].[UFN_GET_ISR103_R]('201001', 'A601000')
-- 신 PROC : SELECT * FROM [dbo].[UFN_GET_ISR103_R]('201001', 'A601000')

-- Drop Proc UFN_GET_ISR103_R
***************************************************************/

CREATE FUNCTION [dbo].[UFN_GET_ISR103_R]
(	
 @ACCYYMM		AS	NVARCHAR(10)		--기준년월
,@CD_DEPT		AS	NVARCHAR(30)		--소속사코드(부서코드로변경)
)
RETURNS @Return_Table TABLE 
(
CD_DEPT				NVARCHAR(10)
,C01_R114_R			NUMERIC(10, 4)	--당월 2~13통산
,C01_R116_R			NUMERIC(10, 4)	--당월14-25회 해당유지율
,C01_R121_R			NUMERIC(10, 4)	--가삭감율
,C01_R123_R			NUMERIC(10, 4)	--지표값
)

BEGIN 

	DECLARE @I_CD_DEPT			AS	NVARCHAR(10)
,		@C01_R114_R				AS	NUMERIC(10, 4)	--당월 2~13통산
,		@C01_R116_R				AS	NUMERIC(10, 4)	--당월14-25회 해당유지율
,		@C01_R121_R				AS	NUMERIC(10, 4)	--가삭감율
,		@C01_R123_R				AS	NUMERIC(10, 4)	--지표값
,		@GASAKGAM_RATE			AS	NUMERIC(10,4)	--가삭감율
,		@PAIDTIMES_MAX			AS	SMALLINT		--MAX회차
,		@PAIDTIMES_MAX_JIPYO	AS	NUMERIC(10,4)	--MAX회차의 지표값
;

	IF @CD_DEPT = '%' OR @CD_DEPT = ''
		SET @I_CD_DEPT = '0000000001';
		
	--지사전체의 소속사명을 보여주기 위한 
	IF LEFT(@CD_DEPT ,2) = 'JI'
		SET @I_CD_DEPT = RTRIM(SUBSTRING(@CD_DEPT, 3, 20));
	ELSE
		SET @I_CD_DEPT = @CD_DEPT;

--2010.10.15 김진숙 BY AHN.S.M
--지사, 지역별 유지율
--당월 2~13통산, 당월 14~25통산, 2-13유지지표값, 가삭감율

--당월 2~13통산
--소숫점 첫째자리 이후 절사
	IF (@CD_DEPT = '0000000001') 
		--KGA에셋 전체
		--회차 = 2 ~ 13 의 유지고 / 모집고
		SELECT	@C01_R114_R = FLOOR((ISNULL(SUM(유지고), 0) / ISNULL(SUM(모집고), 1)) * 1000) / 1000
		FROM	RAW_동양생명_건별유지율  (NOLOCK)  --IS_INCOMEISR103_TYPE3
		WHERE	업적년월 = @ACCYYMM		
		AND		회차 BETWEEN 2 AND 13
		;
	ELSE
		--회차 = 2 ~ 13 의 유지고 / 모집고
		SELECT	@C01_R114_R = FLOOR((ISNULL(SUM(유지고), 0) / ISNULL(SUM(모집고), 1)) * 1000) / 1000
		FROM	RAW_동양생명_건별유지율 A  (NOLOCK)  --IS_INCOMEISR103_TYPE3 A
		INNER JOIN [K-TAMS]..UFN_GET_DEPT_TO_COMPANY3(@I_CD_DEPT) B ON A.점포코드= B.CD_COMPANY	--조회조건
		AND		업적년월 = @ACCYYMM		
		AND		회차 BETWEEN 2 AND 13
		;
		

--당월 14~25통산
	IF (@CD_DEPT = '0000000001') 
		--KGA에셋 전체
		--IS_INCOMEISR103_TYPE3.회차 = 14 ~ 25 의 유지고 / 모집고
		SELECT	@C01_R116_R = FLOOR((ISNULL(SUM(유지고), 0) / ISNULL(SUM(모집고), 1)) * 1000) / 1000
		FROM	RAW_동양생명_건별유지율  (NOLOCK)  --IS_INCOMEISR103_TYPE3
		WHERE	업적년월 = @ACCYYMM		
		AND		회차 BETWEEN 14 AND 25
		;
	ELSE
		--IS_INCOMEISR103_TYPE3.회차 = 14 ~ 25 의 유지고 / 모집고
		SELECT	@C01_R116_R = FLOOR((ISNULL(SUM(유지고), 0) / ISNULL(SUM(모집고), 1)) * 1000) / 1000
		FROM	RAW_동양생명_건별유지율 A  (NOLOCK)  --IS_INCOMEISR103_TYPE3 A
		INNER JOIN [K-TAMS]..UFN_GET_DEPT_TO_COMPANY3(@I_CD_DEPT) B ON A.점포코드= B.CD_COMPANY	--조회조건
		AND		업적년월 = @ACCYYMM
		AND		회차 BETWEEN 14 AND 25
		;

-- 가삭감율/MAX회차/MAX회차의 지표값
	SET @GASAKGAM_RATE = 0;
	SET @PAIDTIMES_MAX = 0;
	SET @PAIDTIMES_MAX_JIPYO = 0;

	IF (@CD_DEPT = '0000000001') 
		--KGA에셋 전체
		--MAX회차 구하기
		SELECT	@PAIDTIMES_MAX = MAX(회차)
		FROM	RAW_동양생명_건별유지율  (NOLOCK)  --IS_INCOMEISR103_TYPE3
		WHERE	업적년월 = @ACCYYMM
		AND		회차 BETWEEN 2 AND 13
		;
	ELSE
		--MAX회차 구하기
		SELECT	@PAIDTIMES_MAX = MAX(회차)
		FROM	RAW_동양생명_건별유지율 A  (NOLOCK) --IS_INCOMEISR103_TYPE3 A
		INNER JOIN [K-TAMS]..UFN_GET_DEPT_TO_COMPANY3(@I_CD_DEPT) B ON A.점포코드= B.CD_COMPANY	--조회조건
		AND		업적년월 = @ACCYYMM
		AND		회차 BETWEEN 2 AND 13
		;

	--MAX회차의 지표값
	IF @PAIDTIMES_MAX = 2
		SET @PAIDTIMES_MAX_JIPYO = 0.99
		;
	ELSE IF @PAIDTIMES_MAX = 3
		SET @PAIDTIMES_MAX_JIPYO = 0.98
		;
	ELSE IF @PAIDTIMES_MAX = 4
		SET @PAIDTIMES_MAX_JIPYO = 0.97
		;
	ELSE IF @PAIDTIMES_MAX = 5
		SET @PAIDTIMES_MAX_JIPYO = 0.96
		;
	ELSE IF @PAIDTIMES_MAX = 6
		SET @PAIDTIMES_MAX_JIPYO = 0.95
		;
	ELSE IF @PAIDTIMES_MAX = 7
		SET @PAIDTIMES_MAX_JIPYO = 0.94
		;
	ELSE IF @PAIDTIMES_MAX = 8
		SET @PAIDTIMES_MAX_JIPYO = 0.93
		;
	ELSE IF @PAIDTIMES_MAX = 9
		SET @PAIDTIMES_MAX_JIPYO = 0.92
		;
	ELSE IF @PAIDTIMES_MAX = 10
		SET @PAIDTIMES_MAX_JIPYO = 0.91
		;
	ELSE IF @PAIDTIMES_MAX = 11
		SET @PAIDTIMES_MAX_JIPYO = 0.9
		;
	ELSE IF @PAIDTIMES_MAX = 12
		SET @PAIDTIMES_MAX_JIPYO = 0.89
		;
	ELSE IF @PAIDTIMES_MAX = 13
		SET @PAIDTIMES_MAX_JIPYO = 0.89
		;

	SET @C01_R123_R = @PAIDTIMES_MAX_JIPYO;

	--@C01_R114_R(당월2-13회 통산유지율)
	-- 2~13회차 건별 유지율 데이터가 없을 경우(즉, 모집고=0) 무조건 가삭감률을 1로 준다.
	IF @PAIDTIMES_MAX IS NULL  
		SET @GASAKGAM_RATE = 1;
	ELSE
		BEGIN
			IF ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) >= 0
				BEGIN
					IF @PAIDTIMES_MAX_JIPYO = 0
						SET @GASAKGAM_RATE = 1;
					ELSE
						SET @GASAKGAM_RATE = FLOOR((@C01_R114_R / @PAIDTIMES_MAX_JIPYO) * 100) / 100;
				END
			ELSE IF ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) < 0 AND ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) >= -3
				SET @GASAKGAM_RATE = 0.95
				;
			ELSE IF ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) < -3 AND ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) >= -5
				SET @GASAKGAM_RATE = 0.9
				;
			ELSE IF ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) < -5 AND ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) >= -10
				SET @GASAKGAM_RATE = 0.8
				;
			ELSE IF ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) < -10 AND ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) >= -15
				SET @GASAKGAM_RATE = 0.7
				;
			ELSE IF ((@C01_R114_R * 100) - (@PAIDTIMES_MAX_JIPYO * 100)) < -15
				SET @GASAKGAM_RATE = 0.5
				;
		END

	--가삭감율
	SET @C01_R121_R = @GASAKGAM_RATE;
	
	INSERT INTO @Return_Table	(	CD_DEPT,
									C01_R114_R,
									C01_R116_R,
									C01_R121_R,
									C01_R123_R
								)
						VALUES	(	@CD_DEPT,
									@C01_R114_R * 100,
									@C01_R116_R * 100,
									@C01_R121_R * 100,
									@C01_R123_R * 100
								)
	;

	RETURN
END






