-- Type: SQL_TABLE_VALUED_FUNCTION
 
CREATE FUNCTION [dbo].[F_유지율_구분별_계약기간]
/*========================================================*/
-- 작성일	:	2019.04.18
-- 작성자	:	오종민
-- 설명		:	유지율 구분별 계약기간 산출
-- 변경이력	:	
 
-- SELECT * FROM F_유지율_구분별_계약기간('201905', '확정')
/*========================================================*/
(	
	@산출년월	AS VARCHAR(6)
	,@마감기준	AS VARCHAR(10)
)


RETURNS @유지율구분별_계약기간 TABLE 
(
	유지구분		VARCHAR(20)
	,유지구분명		VARCHAR(50)
	,계약기간		VARCHAR(50)
	,계약시작일자	VARCHAR(8)
	,계약종료일자	VARCHAR(8)
)
AS
BEGIN
	DECLARE
		@i				INT = 0
		,@원산출년월	VARCHAR(6) = ''

	SET @산출년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112) -- 기존 인트라 기준으로 맞추기 위해 @산출년월 - 1
	SET @원산출년월 = @산출년월

	IF @마감기준 = '확정'
	BEGIN
		SET @산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112) 
	END

	SET	@i = 2

	WHILE @i <= 61
	BEGIN
		INSERT INTO @유지율구분별_계약기간(유지구분, 유지구분명, 계약기간, 계약시작일자, 계약종료일자)
		SELECT	CONVERT(VARCHAR, @i) AS 유지구분
				,@마감기준 + CONVERT(VARCHAR, @i) AS 유지구분명
				,CONVERT(VARCHAR(7), DATEADD(MONTH, -@i + 1, @산출년월 + '01'), 120) AS 계약기간
				,CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출년월 + '01'), 112) + '01' AS 계약시작일자
				,(CASE	WHEN @i = 2
						THEN
							CONVERT(VARCHAR(8), DATEADD(DAY, -1, @산출년월 + '01'), 112)
						ELSE
							CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출년월 + '01'), 112)), 112)
						END) AS 계약종료일자
		SET @i = @i + 1
	END

	INSERT INTO @유지율구분별_계약기간(유지구분, 유지구분명, 계약기간, 계약시작일자, 계약종료일자)
	SELECT	'2~6' AS 유지구분
			,@마감기준 + '2~6' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '6') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '6') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~7' AS 유지구분
			,@마감기준 + '2~7' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '7') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '7') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~8' AS 유지구분
			,@마감기준 + '2~8' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '8') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '8') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~9' AS 유지구분
			,@마감기준 + '2~9' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '9') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '9') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~10' AS 유지구분
			,@마감기준 + '2~10' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '10') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '10') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~11' AS 유지구분
			,@마감기준 + '2~11' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '11') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '11') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~12' AS 유지구분
			,@마감기준 + '2~12' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '12') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '12') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~13' AS 유지구분
			,@마감기준 + '2~13' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '13') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '13') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~14' AS 유지구분
			,@마감기준 + '2~14' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '14') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '14') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~15' AS 유지구분
			,@마감기준 + '2~15' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '15') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '15') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~16' AS 유지구분
			,@마감기준 + '2~16' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '16') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '16') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'7~13' AS 유지구분
			,@마감기준 + '7~13' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '13') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '13') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '7'
	UNION ALL
	SELECT	'2~17' AS 유지구분
			,@마감기준 + '2~17' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '17') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '17') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~18' AS 유지구분
			,@마감기준 + '2~18' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '18') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '18') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~19' AS 유지구분
			,@마감기준 + '2~19' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '19') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '19') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~20' AS 유지구분
			,@마감기준 + '2~20' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '20') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '20') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~21' AS 유지구분
			,@마감기준 + '2~21' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '21') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '21') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~22' AS 유지구분
			,@마감기준 + '2~22' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '22') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '22') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~23' AS 유지구분
			,@마감기준 + '2~23' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '23') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '23') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~24' AS 유지구분
			,@마감기준 + '2~24' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '24') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '24') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'
	UNION ALL
	SELECT	'2~25' AS 유지구분
			,@마감기준 + '2~25' AS 유지구분명
			,(SELECT 계약기간 FROM @유지율구분별_계약기간 WHERE 유지구분 = '25') + ' ~ ' + 계약기간 AS 계약기간
			,(SELECT 계약시작일자 FROM @유지율구분별_계약기간 WHERE 유지구분 = '25') AS 계약시작일자
			,계약종료일자
	FROM	@유지율구분별_계약기간
	WHERE	유지구분 = '2'

	-- 2~25IQA
	INSERT INTO @유지율구분별_계약기간(유지구분, 유지구분명, 계약기간, 계약시작일자, 계약종료일자)
	SELECT	'2~25IQA' AS 유지구분
			,'2~25IQA' AS 유지구분명
			,CONVERT(VARCHAR(7), DATEADD(MONTH, -25, @원산출년월 + '01'), 120) + ' ~ ' + CONVERT(VARCHAR(7), DATEADD(MONTH, -2, @원산출년월 + '01'), 120) AS 계약기간
			,CONVERT(VARCHAR(6), DATEADD(MONTH, -25, @원산출년월 + '01'), 112) + '01' AS 계약시작일자
			,CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -1, @원산출년월 + '01'), 112)), 112) AS 계약종료일자

	RETURN
END