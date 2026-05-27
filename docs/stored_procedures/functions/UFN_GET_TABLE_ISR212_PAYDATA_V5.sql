-- Type: SQL_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_TABLE_ISR212_PAYDATA_V5]
/*========================================================*/
-- 작성일	:	2016.12.26
-- 작성자	:	BSPARK
-- 설명		:	농협손보 장기 원장 보험료와 보유계약 보험료 비교하여 배수만큼 생성
-- 변경이력	:	
-- SELECT * FROM OG_DEPT
-- SELECT * FROM DBO.UFN_GET_TABLE_ISR212_PAYDATA_V5 ('201611')
/*========================================================*/
(
 @업적년월				AS	NVARCHAR(6)
--,@S_PAIDTIMES			AS	SMALLINT
--,@E_PAIDTIMES			AS	SMALLINT
)
RETURNS @Return_Table TABLE 
(	업적년월		NVARCHAR(6)
,	점포코드		NVARCHAR(10)
,	증권번호		NVARCHAR(20)
,	회차			SMALLINT
,	계약관리자		nvarchar(10)
,	계약구분정보	varchar(20)
,	계약상세정보	varchar(100)
,	보험료			NUMERIC(18, 0)
,	환산성적		NUMERIC(18, 0)
,	보험사지급액	NUMERIC(18, 0)
)

BEGIN 
DECLARE	@CUR_업적년월			AS	NVARCHAR(6)
,		@CUR_점포코드			AS	NVARCHAR(10)
,		@CUR_증권번호			AS	NVARCHAR(20)
,		@CUR_회차				AS	SMALLINT
,		@CUR_계약관리자			AS	nvarchar(10)
,		@CUR_계약구분정보		AS	varchar(20)
,		@CUR_계약상세정보		AS	varchar(100)
,		@CUR_보험료				AS	NUMERIC(18, 0)
,		@CUR_원보험료			AS	NUMERIC(18, 0)
,		@CUR_환산성적			AS	NUMERIC(18, 0)
,		@CUR_보험사지급액		AS	NUMERIC(18, 0)
,		@CUR_보험료배수			AS	SMALLINT
;


	/*---------------------------------------------------------------------------------------------------------------*/
	--횟수만큼 지급자료 다건 생성
	DECLARE ISR212CUR1 CURSOR FOR (	SELECT	XX.업적년월,
											XX.점포코드, 
											XX.증권번호, 
											XX.회차, 
											ISNULL(XX.계약관리자,'')		AS 계약관리자,
											ISNULL(XX.계약구분정보,'')		AS 계약구분정보,
		        							ISNULL(XX.계약상세정보,'')		AS 계약상세정보,
					   
		        							ISNULL(XX.보험료, 0)			AS 보험료,
											ISNULL(YY.원보험료, 0)			AS 원보험료,  
		        						    CASE WHEN ROUND(XX.보험료/YY.원보험료,0) - ROUND(XX.보험료/YY.원보험료,5) = 0		--정확하게 나눠서 떨어지는 건만 처리
											  THEN 
													--CASE WHEN ROUND(XX.보험료/YY.원보험료,0)	<> 1 
													--		THEN 
													--			CASE WHEN XX.계약일자 < '20161001' 
													--			   THEN	ISNULL((XX.입금CPC / 0.3 ) / ROUND(XX.보험료/YY.원보험료,0), 0)
													--			   ELSE ISNULL(XX.입금CPC / ROUND(XX.보험료/YY.원보험료,0), 0)
													--			   END
													--ELSE 
													--	CASE WHEN XX.계약일자 < '20161001' 
													--		 THEN	ISNULL(XX.입금CPC / 0.3, 0)
													--		 ELSE ISNULL(XX.입금CPC, 0)
													--		 END
													--END							
													YY.총환산P
											  ELSE 
													CASE WHEN XX.계약일자 < '20161001' 
															 THEN	YY.총환산P			--ISNULL(XX.입금CPC / 0.3, 0)
															 ELSE ISNULL(XX.입금CPC, 0)
															 END
											  END						 AS 환산성적,		--ISNULL(XX.입금CPC, 0) 
										    ISNULL(XX.수수료합계, 0)		AS 보험사지급액,
											CASE WHEN ROUND(XX.보험료/YY.원보험료,0) - ROUND(XX.보험료/YY.원보험료,5) = 0		--정확하게 나눠서 떨어지는 건만 처리
												 THEN ROUND(XX.보험료/YY.원보험료,0)
												 ELSE 1
												 END						AS 보험료배수
									FROM	RAW_농협손보_장기						XX (NOLOCK)
				                            LEFT OUTER JOIN 계약마스터			YY (NOLOCK) ON	YY.보험사코드 = 'ISR212' AND XX.증권번호 = YY.증권번호
					                        LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK)	ON	PT.ISRCORPCD = 'ISR212' AND XX.증권번호 = PT.CONTACTNO
					                        LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK)	ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE
									WHERE	XX.업적년월 = @업적년월
										AND XX.정산CPC >= 0
								)
	OPEN  ISR212CUR1

	FETCH NEXT FROM ISR212CUR1 INTO @CUR_업적년월
								,	@CUR_점포코드
								,	@CUR_증권번호
								,	@CUR_회차
								,	@CUR_계약관리자
								,	@CUR_계약구분정보
								,	@CUR_계약상세정보
								,	@CUR_보험료
								,	@CUR_원보험료
								,	@CUR_환산성적
								,	@CUR_보험사지급액
								,	@CUR_보험료배수

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		--횟수만큼 생성
		WHILE(@CUR_보험료배수 > 1)
		BEGIN
			INSERT INTO @Return_Table
			VALUES (	@CUR_업적년월
					,	@CUR_점포코드
					,	@CUR_증권번호
					,	@CUR_회차 - 1
					,	@CUR_계약관리자
					,	@CUR_계약구분정보
					,	@CUR_계약상세정보
					,	@CUR_원보험료
					,	@CUR_환산성적
					,	@CUR_보험사지급액
					)
			;

			SET @CUR_보험료배수 = @CUR_보험료배수 - 1;
			SET @CUR_회차 = @CUR_회차 - 1;
		END

		FETCH NEXT FROM ISR212CUR1 INTO @CUR_업적년월
									,	@CUR_점포코드
									,	@CUR_증권번호
									,	@CUR_회차
									,	@CUR_계약관리자
									,	@CUR_계약구분정보
									,	@CUR_계약상세정보
									,	@CUR_보험료
									,	@CUR_원보험료
									,	@CUR_환산성적
									,	@CUR_보험사지급액
									,	@CUR_보험료배수
	END

	CLOSE  ISR212CUR1
	DEALLOCATE  ISR212CUR1	

	RETURN
	
END

