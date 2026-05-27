

CREATE PROC [dbo].[P_FAPremiumCalculateV5_정산가능여부]
/*========================================================*/
-- 작성일	:	2016.09.19
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 지사별 정산 산출 가능여부
-- 변경이력	:
-- EXEC P_FAPremiumCalculateV5_정산가능여부 '201610', '0000000001', 'ADMIN'
-- (구)	
-- SELECT	* FROM OG_DEPT WHERE NM_DEPT LIKE '%강남%'
-- EXEC USP_FAPremiumCalculateV5_Close03 '201502','A202001', 'G00'
-- SELECT * FROM FAV5_ACCOUNT_CLOSE WHERE	ACCYYMM = '201502' AND CD_BRANCH = 'A202001'
/*========================================================*/
 @업적년월				AS	NVARCHAR(6)		--업적년월
,@점포코드				AS	NVARCHAR(10)	--지점코드
,@등록사원코드			AS	NVARCHAR(10)	--등록사원코드
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

DECLARE @조직권한코드	AS NVARCHAR(10)		--CD_ORG_AUTHORITY

SELECT @조직권한코드=CD_ORG_AUTHORITY FROM SY_SYSUSER
WHERE NO_EMP = @등록사원코드



	--본사(회사)소속권한인 경우 모두 활성화
	IF @조직권한코드 = '00'
		BEGIN
			IF @점포코드 = '0000000001'
				BEGIN
					SELECT	'T'		AS ABL_CALC		--정산가능
					,		'T'		AS YN_CLOSEBTN	--마감버튼표시
					;
				END
			ELSE
				BEGIN
					--미마감이고 정산버튼 활성일 때
					SELECT	CASE WHEN YN_CLOSE = 'F' AND YN_DISPLAY = 'T'
							THEN 'T'
							ELSE 'F'
							END			AS ABL_CALC
					,		CASE WHEN YN_CLOSE = 'F' AND YN_DISPLAY = 'T'
							THEN YN_CLOSEBTN
							ELSE 'F'
							END			AS YN_CLOSEBTN

					FROM	FAV5_ACCOUNT_CLOSE
					WHERE	ACCYYMM = @업적년월
					AND		CD_BRANCH = @점포코드
					;
				END
		END
	ELSE
		BEGIN
			--가능 여부 체크
			IF @점포코드 = '0000000001'
				BEGIN
					SELECT	'F'		AS ABL_CALC
					,		'F'		AS YN_CLOSEBTN
					;
				END
			ELSE
				BEGIN
					IF NOT EXISTS	(
									SELECT	1
									FROM	FAV5_ACCOUNT_CLOSE
									WHERE	ACCYYMM = @업적년월
									AND		CD_BRANCH = @점포코드
									)
						BEGIN
							SELECT	'F'		AS ABL_CALC
							,		'F'		AS YN_CLOSEBTN
							;
						END
					ELSE
						BEGIN
							--미마감이고 정산버튼 활성일 때
							SELECT	CASE WHEN YN_CLOSE = 'F' AND YN_DISPLAY = 'T'
									THEN 'T'
									ELSE 'F'
									END			AS ABL_CALC
							,		CASE WHEN YN_CLOSE = 'F' AND YN_DISPLAY = 'T'
									THEN YN_CLOSEBTN
									ELSE 'F'
									END			AS YN_CLOSEBTN

							FROM	FAV5_ACCOUNT_CLOSE
							WHERE	ACCYYMM = @업적년월
							AND		CD_BRANCH = @점포코드
							;
						END
				END
		END

END

